# Bash DevOps Toolkit

Small, practical Bash scripts for everyday Linux operations — the kind of
checks a junior DevOps engineer runs before a deploy or after an incident.
No Docker, no cloud account, no laptop-only tooling: everything runs in a
plain terminal.

## Scripts

| Script | What it does |
| --- | --- |
| `disk-alert.sh [mount] [threshold%]` | Prints disk usage; exits 2 with a warning when usage passes the threshold (default `/`, 80%). |
| `health-check.sh [memory-threshold%]` | One-line health snapshot: uptime, load average, memory and disk usage for `/`; exits 2 when memory passes the threshold (default 90%). |
| `log-scan.sh <log-file> [lines]` | Counts and shows `ERROR` / `CRITICAL` lines in the last N lines of a log (default 200). Exits 2 when errors are found. |
| `backup.sh <directory> [backup-dir]` | Creates a timestamped `.tar.gz` backup and keeps only the newest 5 archives for that source. |

## Run the tests

```bash
./tests/test_toolkit.sh
```

13 checks: threshold behaviour, bad input, error detection, clean logs,
missing files, backup creation and rotation, and health-check output.
No network or root needed.

## Why this repo

- Shows Bash scripting alongside the Docker / Kubernetes / Jenkins /
  Terraform work in my other repos.
- Every script is defensive: validates its inputs, prints a clear usage
  line, and uses a meaningful exit code (0 ok, 1 usage error, 2 warning)
  so it can be wired into CI or a cron job later.
