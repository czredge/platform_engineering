# Worksheet: how context changes an answer

Use a new conversation for this lab, so earlier messages don't leak in. Snapshot the VM first, then break nginx with the P1-V11 typo (`lsten` for `listen`).

## The three rounds

Paste each prompt exactly as you sent it, then the answer.

**Round 1:** no context.

```
Why won't my web server start?
```

**Round 2:** add the exact output of `sudo nginx -t`.

```
Why won't my web server start? Here's the output of sudo nginx -t:
<paste it here>
```

**Round 3:** add what you changed, and in which file.

```
<round 2 prompt>
I edited <file> just before it stopped starting. The change was: <what you changed>.
```

## Scores

Estimate tokens as characters ÷ 4 (count the characters you added in each round, not the whole prompt).

| Round | Context added | Tokens (est.) | Correct? | Specific? | Testable in my lab? |
|---|---|---|---|---|---|
| 1 | None | 0 | | | |
| 2 | `nginx -t` output | | | | |
| 3 | The change and the file | | | | |

- **Correct:** the cause it names is the real cause.
- **Specific:** it names the file, the line or the directive, not "check your configuration".
- **Testable:** it tells you a command whose output would prove or disprove it.

## What made the difference

The piece of context that changed the answer most: ______________________

Why it mattered (what the model couldn't know without it): ______________________

## Fix and verify

Fix the typo, then:

```
sudo nginx -t
sudo systemctl restart nginx
curl -s -o /dev/null -w '%{http_code}\n' http://localhost     # 200
```
