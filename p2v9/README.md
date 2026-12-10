# P2-V9 · How AI Works

Stage 2 · Automation and AI · Lesson 21 of 99

*AI is not one thing. See the difference between AI that sorts data and AI that writes text, and why it matters at work.*

**Video:** this lesson's video is linked from chapter P2-V9 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Compare a classification model with a text generator on the same log lines.

## Before you start

Your lab VM, and access to an AI assistant. Time: about 45 minutes, including the video.

## Files

This folder holds:

- [`classify_logs.py`](classify_logs.py)

## Steps

1. Install scikit-learn: `sudo apt install -y python3-sklearn`.
2. Run the classifier, and record the accuracy, and the label and confidence for each new line:
```
$ python3 classify_logs.py
accuracy 1.00
suspicious 0.95 ...
benign     0.91 ...
benign     0.58 ...
```
3. Add three log lines of your own, as the README shows, including one unlike anything in the training data. Run it again, and note what happens to that line.
4. Ask an AI assistant to label the same lines as benign or suspicious, and to explain why.
5. Compare: which was easier to check, which explained itself better, and where each could be wrong.

## You're done when

- [ ] You've recorded the classifier's labels and confidences, before and after your lines.
- [ ] You've written a short comparison of the two approaches.

## If it doesn't work

- **`ModuleNotFoundError: sklearn`.** Install `python3-sklearn`, or use `pip install scikit-learn` in a virtual environment.
- **Your numbers differ from the book's.** The script uses a fixed seed, so they should match until you add lines. Check that you ran the folder's version.

## About this kit

`classify_logs.py` generates its own training data, so it needs no other files. To add your own lines (step 3), append them to the `NEW_LINES` list near the top:

```
NEW_LINES = [
    ...
    "sshd[2301]: Accepted password for bob from 10.0.2.2 port 50610 ssh2",
    "sudo: dave : TTY=pts/2 ; PWD=/home/dave ; USER=root ; COMMAND=/usr/bin/cat /etc/shadow",
    "postfix/smtpd[901]: connect from unknown[192.0.2.10]",
]
```

The data and the split use a fixed seed (`SEED = 17`), so the first run prints exactly the numbers in the book. Changing `NEW_LINES` doesn't change them; changing `SEED` or the generator does.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
