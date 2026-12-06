# Lab 7 — CLI dojo
Aisulu · Started: 08:17 AM · Finished: 10:21 AM

| # | Challenge | Command | Time |
|---|-----------|---------|------|
| 1 | Print the current folder | `cd` | 08:17 AM |
| 2 | Create C:\dojo\a\b\c | `mkdir C:\dojo\a\b\c` | 08:18 AM |
| 3 | Write today's date into info.txt | `date /t > C:\dojo\info.txt` | 08:19 AM |
| 4 | Append computer name, print file | `hostname >> C:\dojo\info.txt` then `type C:\dojo\info.txt` | 08:20 AM |
| 5 | Home folder and computer name | `echo %USERPROFILE% %COMPUTERNAME%` | 08:20 AM |
| 6 | .exe in System32 starting with net | `dir C:\Windows\System32\net*.exe` | 08:21 AM |
| 7 | Count .dll files in System32 | `dir /b C:\Windows\System32\*.dll \| find /c /v ""` | 08:22 AM |
| 8 | IPv4 and default gateway | `ipconfig \| findstr "IPv4 Gateway"` | 08:22 AM |
| 9 | MAC address | `getmac` | 08:22 AM |
| 10 | Ping gateway twice | `ping -n 2 10.0.2.1` | 08:27 AM |
| 11 | IP of ubuntu.com and DNS server | `nslookup ubuntu.com` | 08:28 AM |
| 12 | Route to 8.8.8.8 without lookups | `tracert -d 8.8.8.8` | 08:29 AM |
| 13 | PID listening on port 135 | `netstat -ano \| findstr :135` | 08:30 AM |
| 14 | PID to program name | `tasklist /FI "PID eq 564"` | 08:31 AM |
| 15 | Start and end Notepad | `start notepad` then `taskkill /IM notepad.exe /F` | 08:32 AM |
| 16 | svchost.exe with services | `tasklist /svc /FI "IMAGENAME eq svchost.exe"` | 08:33 AM |
| 17 | Files in Logs changed in last 7 days | `forfiles /p C:\Windows\Logs /s /d +11/30/2026 /c "cmd /c echo @path @fdate"` | 09:38 AM (rerun with paths/dates) |
| 18 | Last boot time | `systeminfo \| findstr /C:"System Boot Time"` | 08:35 AM |
| 19 | Mirror dojo, skip txt, log | `robocopy C:\dojo C:\dojo-copy /MIR /XF *.txt /LOG:C:\Users\%USERNAME%\dojo-robocopy2.log` | 09:46 AM (rerun with proof.dat) |
| 20 | Check system files, no repair | `sfc /verifyonly` | 10:21 AM |

## Challenge 20 — what the result means
`Windows Resource Protection did not find any integrity violations.` — this means all protected Windows system files were scanned and match their valid baseline versions with no corruption. The `/verifyonly` switch checks file integrity without modifying or repairing anything (repairing corrupted files would require `sfc /scannow`).

## Read the help
- 17: `forfiles /?` — switch `/d +date` selects files modified on or after the date; `/d -N` selects files older than N days, so I used an absolute date (`+11/30/2026`) together with `/c "cmd /c echo @path @fdate"` to print full paths and dates.
- 19: `robocopy /?` — `/MIR` (mirror directory tree), `/XF *.txt` (exclude `.txt` files), `/LOG:` (write output to a log file).

## Five hardest
[evidence/output-for-five-hardest.txt](evidence/output-for-five-hardest.txt) — output of challenges 13, 16, 17, 18, 19 (final verified outputs for 17 and 19 are in the `rerun` / `final rerun` blocks).

## What did not work the first time
- On challenge 10, I initially pinged my own IPv4 address (`10.0.2.3`) instead of the Default Gateway (`10.0.2.1`) from `ipconfig`; the Windows VM also froze right after and had to be restarted at `08:26 AM` before rerunning the ping.
- On challenge 12, `tracert -d 8.8.8.8` timed out on intermediate hops (2–17), most likely because the VM's NAT adapter does not pass back ICMP Time Exceeded replies; the trace reached `8.8.8.8` on hop 18.
- On challenge 17, running `forfiles` without `/c` printed only file names, without full paths or modification dates; adding `/c "cmd /c echo @path @fdate"` fixed that. Separately, `C:\Windows\Logs\MeasuredBoot\` gave `Access is denied` in a standard prompt; I did not need that folder's contents for the answer, so I left it.
- On challenge 19, `C:\dojo` initially contained only `.txt` files (`Copied: 0`), and writing `/LOG:C:\dojo-robocopy2.log` to the root of `C:\` failed with `ERROR 5 (Access is denied)` in a standard prompt; creating `proof.dat` and saving the log to `C:\Users\%USERNAME%\dojo-robocopy2.log` resolved both issues.
- On challenge 20, the first run of `sfc /verifyonly` returned `There is a system repair pending which requires reboot to complete`, so I rebooted the guest via `shutdown /r /t 0` and ran `sfc /verifyonly` again until it completed at 100%.

## AI use
## AI use
Used an AI assistant for occasional command syntax explanations and troubleshooting guidance (`Access is denied`, `forfiles` date formatting). All commands and testing were executed by me in the guest, and I compiled and verified the final `README.md`.
