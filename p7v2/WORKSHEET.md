# Worksheet: capacity planning

**Task:** load test with k6 to find the breaking point and write a capacity note with a clear limit.

1. Record a baseline under normal traffic.
2. Run a stepped load test with the real traffic mix; stop it automatically when it's clearly broken.
3. Find the knee: the rate where latency bends. Find what saturates.
4. Find *how* it breaks: errors at the app vs at the edge, and why.
5. Write the note: the limit with its condition, headroom, growth, actions with owners, when to retest.

**Hand in:** the k6 summaries, the per-minute table, and the capacity note.
