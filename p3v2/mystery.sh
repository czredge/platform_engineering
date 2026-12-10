#!/bin/bash
# mystery.sh: loads ONE resource (CPU, memory or disk) for 90 seconds, chosen at random and not shown.
# Find which one with uptime, vmstat, top, free and iostat. Run it only in your practice lab.
set -e
command -v stress-ng >/dev/null || { echo "install stress-ng first: sudo apt install stress-ng"; exit 1; }
case $((RANDOM % 3)) in
  0) stress-ng --cpu "$(( $(nproc) * 2 ))" --timeout 90s >/dev/null 2>&1 & ;;
  1) stress-ng --vm 1 --vm-bytes 60% --vm-keep --timeout 90s >/dev/null 2>&1 & ;;
  2) stress-ng --hdd 2 --hdd-bytes 512M --timeout 90s >/dev/null 2>&1 & ;;
esac
echo "Mystery load running for 90 seconds (PID $!). Go find it."
echo "Answer: run 'ps -o args= -p $!' AFTER you've written your evidence."
