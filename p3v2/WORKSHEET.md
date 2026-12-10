# Worksheet: find the saturated resource

For every step, paste the command output and circle (or bold) the number that proves your answer.

1. **Baseline.** `nproc; free -h; uptime; vmstat 1 5` on the idle VM.
2. **CPU.** `stress-ng --cpu $(( $(nproc) * 2 )) --timeout 60s &` then `vmstat 1 5` and `top -b -n1 -o %CPU | head -15`.
   - Utilization evidence: ______  Saturation evidence (`r` vs CPUs): ______
3. **Memory.** `stress-ng --vm 1 --vm-bytes 50% --vm-keep --timeout 60s &` then `free -h` and `vmstat 1 5`.
   - What did `available` do? Did `si`/`so` move (only if you have swap)?
4. **Disk.** `stress-ng --hdd 2 --hdd-bytes 512M --timeout 60s &` then `vmstat 1 5` and `iostat -x 1 3`.
   - Which iostat report do you ignore, and why? Utilization: ____ Queue (`aqu-sz`): ____ Wait (`w_await`): ____
5. **Mystery.** `./mystery.sh`, then find the bottleneck using only the commands above. Write your answer and evidence, then check it.

**Reflect:** which two numbers would you put on a dashboard for each resource, and why?
