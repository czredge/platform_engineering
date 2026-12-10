#!/usr/bin/env python3
"""cost.py: monthly cost per team, from what each namespace reserves (requests) and uses (Prometheus, last 30 minutes).
Each namespace pays for max(requested, used): what it holds back from others. The rest of the node is idle, and someone pays for that too."""
import json, subprocess, sys
NODE_PRICE = float(sys.argv[1]) if len(sys.argv) > 1 else 70.0   # $/month for the node: an example price; use your own bill
def sh(*a): return subprocess.run(a, capture_output=True, text=True, check=True).stdout
def q(expr):
    out = sh("kubectl", "-n", "monitoring", "exec", "deploy/prometheus-server", "--", "wget", "-qO-", "http://localhost:9090/api/v1/query?query=" + __import__("urllib.parse").parse.quote(expr))
    return {r["metric"].get("namespace", ""): float(r["value"][1]) for r in json.loads(out)["data"]["result"]}
def cpu(v): return float(v[:-1]) / 1000 if v.endswith("m") else float(v)
def mem(v):
    units = {"Ki": 2**10, "Mi": 2**20, "Gi": 2**30}
    return float(v[:-2]) * units[v[-2:]] / 2**30 if v[-2:] in units else float(v) / 2**30
node = json.loads(sh("kubectl", "get", "nodes", "-o", "json"))["items"][0]["status"]["allocatable"]
node_cpu, node_mem = cpu(node["cpu"]), mem(node["memory"])
teams = {n["metadata"]["name"]: n["metadata"].get("labels", {}).get("team", "(no owner)") for n in json.loads(sh("kubectl", "get", "ns", "-o", "json"))["items"]}
req = {}
for p in json.loads(sh("kubectl", "get", "pods", "-A", "--field-selector=status.phase=Running", "-o", "json"))["items"]:
    r = req.setdefault(p["metadata"]["namespace"], [0.0, 0.0])
    for c in p["spec"]["containers"]:
        rq = c.get("resources", {}).get("requests", {})
        r[0] += cpu(rq.get("cpu", "0")); r[1] += mem(rq.get("memory", "0"))
used_cpu = q('sum by (namespace) (rate(container_cpu_usage_seconds_total{container!=""}[30m]))')
used_mem = q('avg_over_time((sum by (namespace) (container_memory_working_set_bytes{container!=""}))[30m:1m]) / 2^30')   # sum first, then average: replaced pods aren't counted twice
rows, total = [], 0.0
for ns in sorted(set(req) | set(used_cpu)):
    rc, rm = req.get(ns, [0, 0]); uc, um = used_cpu.get(ns, 0), used_mem.get(ns, 0)
    cost = NODE_PRICE * (0.5 * max(rc, uc) / node_cpu + 0.5 * max(rm, um) / node_mem)
    total += cost; rows.append((cost, teams.get(ns, "?"), ns, rc, uc, rm, um))
print(f"{'team':12} {'namespace':12} {'CPU req':>8} {'CPU used':>9} {'mem req':>8} {'mem used':>9} {'$/month':>8}")
for cost, team, ns, rc, uc, rm, um in sorted(rows, reverse=True):
    print(f"{team:12} {ns:12} {rc:8.2f} {uc:9.3f} {rm:7.2f}G {um:8.2f}G {cost:8.2f}")
print(f"{'idle':25} {'':48} {NODE_PRICE - total:8.2f}")
by_team = {}
for cost, team, *_ in rows: by_team[team] = by_team.get(team, 0) + cost
print("by team: " + ", ".join(f"{t} ${c:.2f}" for t, c in sorted(by_team.items(), key=lambda x: -x[1])))
print(f"node: {node_cpu:g} CPU, {node_mem:.1f} GiB, ${NODE_PRICE:.0f}/month (example price)")
