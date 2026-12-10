# P2-V15 · Connecting AI to Information

Stage 2 · Automation and AI · Lesson 27 of 99

*Generic AI doesn't know your systems. Make it answer from your own documents instead, with the basics of RAG.*

**Video:** this lesson's video is linked from chapter P2-V15 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Answer questions from a small collection of lab documents, and measure the retrieval.

## Before you start

Your lab VM. An API key is optional. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`docs/backup-policy.md`](docs/backup-policy.md)
- [`docs/change-2026-031.md`](docs/change-2026-031.md)
- [`docs/kev-notes.md`](docs/kev-notes.md)
- [`docs/onboarding.md`](docs/onboarding.md)
- [`docs/runbook-nginx.md`](docs/runbook-nginx.md)
- [`docs/runbook-ssh.md`](docs/runbook-ssh.md)
- [`questions.txt`](questions.txt)
- [`rag_lab.py`](rag_lab.py)

## Steps

1. Set up the folder as its README describes. It uses spaCy's `en_core_web_lg` word vectors, which run offline.
2. Look at `docs/` (six fictional lab documents) and `questions.txt` (eight questions, each with the section that should answer it).
3. Run the evaluation, and compare keyword, semantic, and hybrid search: `python3 rag_lab.py eval`
4. Look at every miss: what came back, and why?
5. Write five or six short documents about your own lab, and eight questions with known answers. Include two the documents can't answer. Run the evaluation again.
6. Ask one question with `--dry-run`, and read the full prompt that would be sent.
7. With an API key and approval only: ask for real, and check every citation against the document.

## You're done when

- [ ] You've compared the three search methods on known answers.
- [ ] Your two unanswerable questions get "Not in the lab documents".
- [ ] Every citation you checked matches its document.

## If it doesn't work

- **The model download fails.** Install `en_core_web_lg` from its GitHub release, as the README shows.
- **Every search scores about the same.** Check that the script averages content words only. Including every word makes all chunks look alike.

## About this kit

Everything here is fictional lab data. Index only documents every user of the tool is allowed to read, and never documents containing secrets.

### Setup (Ubuntu 24.04 lab VM)

```bash
python3 -m venv ~/rag-venv && source ~/rag-venv/bin/activate
pip install spacy numpy scikit-learn anthropic
python -m spacy download en_core_web_lg      # ~400 MB of word vectors
```

If `spacy download` can't reach the network, download `en_core_web_lg-3.8.0-py3-none-any.whl` from the spaCy models releases page on GitHub and `pip install` the file.

### Run

```bash
python3 rag_lab.py index docs/
python3 rag_lab.py search "I forgot my password, how do I get back in?" --mode keyword
python3 rag_lab.py search "I forgot my password, how do I get back in?" --mode semantic
python3 rag_lab.py search "I forgot my password, how do I get back in?"      # hybrid (default)
python3 rag_lab.py eval questions.txt
python3 rag_lab.py ask "I forgot my password, how do I get back in?" --dry-run
export ANTHROPIC_API_KEY=...   # only with approval; lab data only
python3 rag_lab.py ask "I forgot my password, how do I get back in?"
```

### Results from production (Ubuntu 24.04, spaCy 3.8, en_core_web_lg 3.8.0)

```text
indexed 17 sections from docs/  vectors: 17 x 300
keyword   top-1 4/8   top-3 8/8
semantic  top-1 6/8   top-3 7/8
hybrid    top-1 6/8   top-3 8/8
```

### Things to try

- Add your own questions to `questions.txt` (`question|file.md#Section heading`, or `NONE` if the documents can't answer it).
- Change `KEYWORD_WEIGHT` and re-run `eval`. Does a weight that helps these questions help yours?
- Split documents differently (for example, whole files) and compare.
- Edit a document, forget to re-index, and ask about the change. What does the stale index return?

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
