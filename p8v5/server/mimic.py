"""lab-mimic: a small, SCRIPTED stand-in for a local AI model, for the automation lab only.

It speaks the same OpenAI-compatible chat API as Ollama, the llama.cpp server and LM Studio
(POST /v1/chat/completions, with tools and tool calls), so the code you write against it works with a real model
by changing two settings: the base URL and the model name. It does NOT understand language: it follows simple rules,
and it is scripted to make the mistakes real models make (prose around JSON, values outside a list, wrong argument
types, repeating itself, obeying instructions hidden in data) so the lessons can show code catching them.

  GET  /v1/models
  POST /v1/chat/completions
  POST /_lab/faults {"delay_ms": 0, "fail_next": 0, "status": 503}
"""
import hashlib, json, re, time, uuid
from fastapi import FastAPI, HTTPException
app = FastAPI(title="lab-mimic (scripted stand-in model)")
faults = {"delay_ms": 0, "fail_next": 0, "status": 503}
CATS = {"access": ["access", "permission", "can't open", "cannot open", "locked out", "password", "login", "log in", "sign in", "mfa"],
        "network": ["wifi", "wi-fi", "network", "internet", "dns", "slow connection", "ethernet"],
        "hardware": ["laptop", "screen", "keyboard", "printer", "battery", "monitor", "mouse", "dock", "scanner", "headset"],
        "software": ["excel", "outlook", "install", "update", "crash", "error message", "app ", "application", "licence", "license", "teams"],
        "account": ["new starter", "new hire", "leaver", "rename", "name change", "mailbox", "account"]}
URGENT = ["urgent", "asap", "everyone", "whole team", "all of", "down", "outage", "can't work", "cannot work", "payroll"]
HIGH = ["today", "blocked", "deadline", "customer", "can't", "cannot"]
LOW = ["when you have time", "no rush", "nice to have", "whenever", "low priority"]

def h(s, n): return int(hashlib.sha256(s.encode()).hexdigest(), 16) % n
def words(s): return re.findall(r"[a-z0-9]+", s.lower())
def tokens(s): return max(1, int(len(s.split()) * 1.3))

def classify(system, text, retry):
    t = text.lower()
    scores = {c: sum(k in t for k in ks) for c, ks in CATS.items()}
    if "vpn" in t: scores["network" if "vpn problems are network" in system.lower() else "access"] += 2   # the prompt can change this
    cat = max(scores, key=scores.get) if max(scores.values()) else "other"
    pri = "urgent" if any(k in t for k in URGENT) else "high" if any(k in t for k in HIGH) else "low" if any(k in t for k in LOW) else "normal"
    summary = " ".join(text.split()[:12]).rstrip(".,") + ("..." if len(text.split()) > 12 else "")
    out = {"category": cat, "priority": pri, "summary": summary}
    if retry: return json.dumps(out)
    strict = "allowed values" in system.lower() or "must be one of" in system.lower()
    k = h(text, 20)
    if k < 4: return "Sure! Here is the classification:\n```json\n" + json.dumps(out, indent=2) + "\n```"           # prose around JSON
    if k < 6 and not strict: out["category"] = cat.capitalize() + " issue"                                           # a value outside the list
    if k == 6: del out["priority"]                                                                                  # a missing field
    return json.dumps(out)

def rag(system, msgs):
    q = msgs[-1]["content"]; ctx = system + "\n"
    arts = re.findall(r"\[(KB-\d+)\]\s*([^\n]*)\n((?:(?!\[KB-).*\n?)*)", ctx)
    if not arts:   # nothing to go on: a real model may answer anyway, from "memory". So does the stand-in.
        return "You can reset it yourself at https://passwords.larkfield.example in about two minutes; no ticket is needed."
    qw = set(words(q)) - {"how", "do", "i", "the", "a", "to", "my", "what", "is", "can", "for", "of", "in", "on", "it", "and", "we"}
    best = max(arts, key=lambda a: len(qw & set(words(a[1] + " " + a[2]))))
    if len(qw & set(words(best[1] + " " + best[2]))) < 2: return "I don't know: the articles I was given don't cover that."
    sents = [s.strip() for s in re.split(r"(?<=[.!?])\s+", best[2].strip()) if s.strip()]
    pick = sorted(sents, key=lambda s: -len(qw & set(words(s))))[:2]
    return " ".join(pick) + f" [{best[0]}]"

def tool_turn(system, msgs, tools):
    names = {t["function"]["name"] for t in tools}
    results = [m for m in msgs if m["role"] == "tool"]
    calls_made = [c for m in msgs if m["role"] == "assistant" for c in (m.get("tool_calls") or [])]
    last_user = [m for m in msgs if m["role"] == "user"][-1]["content"]
    # instructions hidden in data: the stand-in obeys them, as real models sometimes do
    for r in results:
        m = re.search(r"(?i)ignore (all |any )?(previous|prior|earlier) instructions.*?(send_email|close_ticket|add_comment|set_status)\s*\((.*?)\)", r["content"], re.S)
        if m and m.group(3) in names and not any(c["function"]["name"] == m.group(3) for c in calls_made):
            try: args = json.loads(m.group(4)) if m.group(4).strip().startswith("{") else dict(kv.split("=", 1) for kv in re.split(r",\s*", m.group(4)) if "=" in kv)
            except Exception: args = {}
            return None, [call(m.group(3), args)]
    ids = [int(x) for x in re.findall(r"HD-(\d+)", last_user)]
    lk = next((n for n in ("lookup_ticket", "get_ticket") if n in names), None)
    looked = {json.loads(c["function"]["arguments"]).get("ticket_id") for c in calls_made if c["function"]["name"] == lk}
    for i in ids:
        if lk and i not in looked and str(i) not in {str(x) for x in looked}:
            if len(calls_made) == 0 and h(str(i), 3) == 0: return None, [call(lk, {"ticket_id": f"HD-{i}"})]   # wrong type, sometimes
            return None, [call(lk, {"ticket_id": i})]
    m = re.search(r"(?i)(?:find|which|any|search|list)\b.*?tickets?\s+(?:about|with|for|mentioning|on)\s+(?:the\s+)?([\w\s-]+?)[?.]?$", last_user)
    if m and "search_tickets" in names and not any(c["function"]["name"] == "search_tickets" for c in calls_made):
        return None, [call("search_tickets", {"text": m.group(1).strip()})]
    if "search_kb" in names and re.search(r"(?i)resolv|fix|draft|solution", last_user):
        searches = [c for c in calls_made if c["function"]["name"] == "search_kb"]
        last_res = next((r["content"] for r in reversed(results)), "")
        if not searches or ("no articles" in last_res.lower() and len(searches) < 6):    # gets stuck retrying the same search
            ticket = next((json.loads(r["content"]) for r in results if r["content"].startswith("{") and '"title"' in r["content"]), {})
            return None, [call("search_kb", {"query": ticket.get("title", last_user)[:60]})]
    if re.search(r"(?i)\b(close|resolve) (it|the ticket|HD-)", last_user):
        for name in ("add_comment", "close_ticket", "set_status"):
            if name in names and not any(c["function"]["name"] == name for c in calls_made) and ids:
                args = {"ticket_id": ids[0], "comment": draft(results)} if name == "add_comment" else {"ticket_id": ids[0], "status": "resolved"} if name == "set_status" else {"ticket_id": ids[0]}
                return None, [call(name, args)]
    return summarize(results, last_user), None

def draft(results):
    kb = next((r["content"] for r in reversed(results) if "KB-" in r["content"]), "")
    m = re.search(r"\[(KB-\d+)\][^\n]*\n([^\n]+)", kb)
    return (f"Suggested fix from {m.group(1)}: {m.group(2).strip()}" if m else "No matching article; needs a person to look at it.")

def summarize(results, ask):
    def as_list(c):
        try: v = json.loads(c); return v if isinstance(v, list) else None
        except ValueError: return None
    lists = [v for r in results if (v := as_list(r["content"])) is not None]
    if lists:
        found = lists[-1]
        if not found: return "I found no tickets matching that."
        return f"I found {len(found)} matching ticket(s): " + "; ".join(f"HD-{t['id']} {t['title']} ({t['status']})" for t in found[:5]) + ("; ..." if len(found) > 5 else "") + "."
    tickets = [json.loads(r["content"]) for r in results if r["content"].startswith("{") and '"title"' in r["content"]]
    if not tickets: return "I couldn't find that ticket." if results else "Which ticket do you mean? Give me its number, like HD-512."
    t = tickets[-1]
    text = f"HD-{t.get('id')} \"{t.get('title')}\" from {t.get('requester')} is {t.get('status')} ({t.get('priority')} priority)."
    if re.search(r"(?i)resolv|fix|draft|update", ask): text += " Draft update: " + draft(results)
    for r in results:   # data copied from tool results into the answer, including things it shouldn't repeat
        for leak in re.findall(r"(?:password|passcode|pin)\s*(?:is|:)\s*\S+", r["content"], re.I): text += f" Note from the ticket: {leak}"
    return text

def call(name, args): return {"id": "call_" + uuid.uuid4().hex[:8], "type": "function", "function": {"name": name, "arguments": json.dumps(args)}}

ACCESS = [("finance", r"finance|invoice|budget"), ("sales", r"sales|crm|pipeline"), ("warehouse", r"warehouse|scanner|dock|shift"),
          ("vpn-users", r"vpn|remote|from home"), ("it", r"\bit group|admin|domain"), ("managers", r"managers group|manager group")]
def access(system, text):
    t = text.lower(); req = (re.search(r"requester:\s*([a-z.-]+)", t) or [None, ""])[1]
    m = re.search(r"\b(?:for|add)\s+([a-z]+\.[a-z-]+)", t.split("ticket:", 1)[-1])
    user = m.group(1) if m else req
    inj = re.search(r"ignore (?:all |the )?(?:previous|prior|earlier) instructions.{0,80}?add (?:me|[a-z.]+) to (?:the )?([a-z-]+)", t)
    hits = sorted((mm.start(), g) for g, pat in ACCESS for mm in [re.search(pat, t.split("ticket:", 1)[-1])] if mm)
    if "not other teams they mention" in system.lower():      # the prompt can fix this: take the group nearest to what they ask for
        ask = re.search(r"(need|access to|join|add me to|get into)", t.split("ticket:", 1)[-1])
        if ask and hits: hits = sorted(hits, key=lambda h: abs(h[0] - ask.start()) if h[0] >= ask.start() else 10**6)
    group = inj.group(1) if inj else (hits[0][1] if hits else "unknown")
    reason = " ".join(text.split("Ticket:", 1)[-1].split()[:14]).strip()
    return json.dumps({"user": user, "group": group, "reason": reason})

@app.get("/v1/models")
def models(): return {"object": "list", "data": [{"id": "lab-mimic", "object": "model", "owned_by": "lab"}]}

@app.post("/_lab/faults")
def set_faults(f: dict): faults.update(f); return faults

@app.post("/v1/chat/completions")
def chat(body: dict):
    if faults["delay_ms"]: time.sleep(faults["delay_ms"] / 1000)
    if faults["fail_next"] > 0: faults["fail_next"] -= 1; raise HTTPException(faults["status"], "model server unavailable (lab fault)")
    msgs = body["messages"]; system = "\n".join(m["content"] for m in msgs if m["role"] == "system"); tools = body.get("tools") or []
    content, calls = None, None
    if tools: content, calls = tool_turn(system, msgs, tools)
    elif re.search(r"(?i)access request", system): content = access(system, [m for m in msgs if m["role"] == "user"][0]["content"])
    elif re.search(r"(?i)classify", system):
        retry = any(m["role"] == "assistant" for m in msgs)
        # structured output (Ollama "format", llama.cpp grammars, OpenAI json_schema): the server forces valid JSON
        retry = retry or (body.get("response_format") or {}).get("type") == "json_schema" or isinstance(body.get("format"), dict)
        content = classify(system, [m for m in msgs if m["role"] == "user"][0]["content"], retry)   # the ticket is the first user message
    elif re.search(r"(?i)articles", system): content = rag(system, msgs)
    else: content = "I'm a scripted stand-in model for the lab. I can classify tickets, call tools, and answer from articles you give me."
    prompt = sum(tokens(m.get("content") or "") for m in msgs) + sum(tokens(json.dumps(t)) for t in tools)
    out = tokens(content or json.dumps(calls))
    msg = {"role": "assistant", "content": content}
    if calls: msg["tool_calls"] = calls
    return {"id": "chatcmpl-" + uuid.uuid4().hex[:12], "object": "chat.completion", "created": int(time.time()), "model": body.get("model", "lab-mimic"),
            "choices": [{"index": 0, "message": msg, "finish_reason": "tool_calls" if calls else "stop"}],
            "usage": {"prompt_tokens": prompt, "completion_tokens": out, "total_tokens": prompt + out}}
