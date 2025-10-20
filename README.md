# Scan nmap Over Range

This helper script uses nmap to iterate an IPv4 range, perform host discovery (and optionally port/service scans), and save findings to `Results.txt`.

## Quick usage

```sh
# run from a bash shell (WSL, Git Bash, macOS, Linux):
./nmap.bash
# or
bash nmap.bash
```

## What it does

- Iterates over an IP range defined at the top of the script (octets 1–4).
- By default it runs a host discovery (`nmap -sn`) for each IP and logs IPs that are "up".
- If you set `scan_open_ports=true` in the script, it runs `nmap -sV --open` for each host to list open ports and services.
- The script writes results to `Results.txt` and includes any reverse-DNS names reported by nmap.

## Configurable variables
Editable at top of `nmap.bash`

- `OUTPUTFILE` — output file (default `Results.txt`).
- `scan_open_ports` — set to `true` to scan for open ports and services; `false` to only check whether hosts are up.
- `octet1`, `octet2` — fixed first two octets of the range.
- `start_octet3`, `end_octet3` — range for the third octet.
- `start_octet4`, `end_octet4` — range for the fourth octet.
- `OUTPUTFILE` — output file (default `Results.txt`).

## Requirements

- `bash` (or compatible shell such as WSL/Git Bash/MSYS2)
- `nmap` (must be in PATH)
- common Unix utilities: `sed`, `grep`, `mkdir`

## Notes

- The script checks for `nmap` and will exit with a message if it's not installed.
- `scan_open_ports=true` will run a service/version scan (`-sV`) and may be slower. For large ranges, leave it `false` to only perform fast host discovery (`-sn`).
- Certain nmap scan types or OS/service detection features may require elevated privileges; the shipped script uses options that generally work without root, but adjust if you need raw-socket scans.
- The script logs a header line for each third-octet block and appends results to `Results.txt`. If you re-run the script it will overwrite `Results.txt` (the script truncates the file at start).
- The run can take a long time for large ranges. To keep it running after you disconnect use `screen`, `tmux`, `nohup`, or run it in the background.

## Output

- When `scan_open_ports=false` the output lines are of the form:

	IP: hostname

- When `scan_open_ports=true` a block per host with open ports is written. Example block:

	192.0.2.1: example-host
	PORT     STATE SERVICE
	22/tcp   open  ssh
	80/tcp   open  http
	------------------------------------

- Results are written to `Results.txt` in the same directory as the script.
