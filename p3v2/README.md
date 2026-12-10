# P3-V2 · Linux Performance Basics

Stage 3 · Linux and Networking for Production · Lesson 33 of 99

*The server is slow, and everyone has a guess. Learn to find the saturated resource in a minute, with vmstat, top, free, and iostat, and the USE method.*

**Video:** this lesson's video is linked from chapter P3-V2 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Generate load with `stress-ng`, and identify which resource is saturated, with evidence.

## Before you start

Your lab VM. Install the tools: `sudo apt install -y sysstat stress-ng`. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`mystery.sh`](mystery.sh)

## Steps

1. Record a baseline on the idle VM:
```
nproc; free -h; uptime
vmstat 1 5
iostat -x 1 3
```
2. Load each resource in turn, and while it runs, watch it in a second terminal with `vmstat 1`, `top`, `free -h`, or `iostat -x 1`:
```
stress-ng --cpu 4 --timeout 60s
stress-ng --vm 1 --vm-bytes 5G --vm-hang 0 --timeout 60s
stress-ng --hdd 2 --timeout 60s
```
Use about two-thirds of your VM's memory for `--vm-bytes`.
3. For each, copy the line that proves utilization, and the line that proves saturation, into a table.
4. Run the folder's mystery script, and name the bottleneck from evidence alone.

| Resource | Utilization evidence | Saturation evidence |
|---|---|---|
| CPU | `vmstat`: `us` 100, `id` 0 | `vmstat`: `r` 4 on 2 CPUs |

## You're done when

- [ ] You have a baseline, and a utilization and saturation line for CPU, memory, and disk.
- [ ] You've named the mystery bottleneck, with the evidence.

## If it doesn't work

- **`iostat` isn't found.** Install `sysstat`.
- **The memory test gets killed.** You asked for more than the VM can give: that's the OOM killer at work. Use a smaller `--vm-bytes`, and note it in your table.
- **Every first line looks calm.** The first `vmstat` line and the first `iostat` report are averages since boot. Read the second one onward.

## About this kit

Run everything inside your practice lab VM. `stress-ng` deliberately overloads the machine, so never run it on a shared or production system.

```bash
sudo apt install -y sysstat stress-ng     # iostat and stress-ng
nproc; free -h; uptime; vmstat 1 5        # your baseline
```

| File | What it is |
|---|---|
| `WORKSHEET.md` | the task, step by step, with space for your evidence |
| `mystery.sh` | loads CPU, memory or disk for 90 seconds, without saying which |

Memory test: keep `--vm-bytes` at or below about 60% of your RAM, or the kernel's OOM killer may stop other processes.

These files are examples for your practice lab. Read them before you run them, and adapt them to your setup.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
