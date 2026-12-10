# Worksheet: the slowest step

1. Deploy Tempo and the collector, and turn tracing on in both shop services. Check that log lines now carry `trace_id`.
2. Search for checkout traces. Print one with `traceview.py`. Which span is the longest?
3. Look for **gaps**: time inside a span that no child span covers. What could be happening there? Add a span to find out.
4. Find a checkout slower than 100 ms. What made it slow?
5. Read the collector's tail-sampling counters. How many traces were kept? Were any errors dropped?
6. Start from a failed checkout in the logs and open its trace. How long after the request could you see it, and why?
