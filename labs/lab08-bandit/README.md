# Lab 8 — Bandit 0–12, and my first bash script
Aisulu S · Date: 13.12.2026

## Levels

| Level | Command | Reasoning |
| :--- | :--- | :--- |
| `0 → 1` | `cat readme` | The level goal states the password is stored in a file called `readme` in the home directory, and `ls` confirmed it is there. |
| `1 → 2` | `cat ./-` | Passing `-` alone makes `cat` read from standard input, so prefixing `./` forces the shell to pass it as a file path. |
| `2 → 3` | `cat -- "--spaces in this filename--"` | Double quotes prevent word splitting on spaces, and `--` stops `cat` from interpreting the leading dashes as options. |
| `3 → 4` | `cat inhere/...Hiding-From-You` | Listing `inhere` with `ls -la` revealed a hidden file starting with a dot that plain `ls` skips, allowing `cat` to read it. |
| `4 → 5` | `file inhere/*` and `cat inhere/-file07` | Running `file` on every file inside `inhere/` showed that `-file07` is the only ASCII text file among raw data files. |
| `5 → 6` | `find inhere -type f -size 1033c ! -executable -exec cat {} +` | Searching inside `inhere/` by exact byte size (`1033c`) and non-executable permissions isolated the single matching file. |
| `6 → 7` | `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null` and `cat /var/lib/dpkg/info/bandit7.password` | Searching from `/` by owner, group, and 33-byte size while hiding permission errors (`2>/dev/null`) located the password file. |
| `7 → 8` | `grep "millionth" data.txt` | Searching `data.txt` with `grep` filtered thousands of lines down to the single line containing the keyword `millionth`. |
| `8 → 9` | `sort data.txt \| uniq -u` | Because `uniq -u` only checks adjacent lines, sorting `data.txt` first grouped duplicates together and left the one unique line. |
| `9 → 10` | `strings data.txt \| grep "=="` | Since `data.txt` is mostly binary data, `strings` extracted readable text sequences and `grep` matched the line preceded by `=` signs. |
| `10 → 11` | `base64 -d data.txt` | The level goal specifies Base64-encoded data, so `base64 -d` decoded `data.txt` back into the plain-text password. |
| `11 → 12` | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | Shifting both halves of the uppercase and lowercase Latin alphabet by 13 positions in `tr` reversed the ROT13 cipher. |
| `12 → 13` | `xxd -r data.txt > data.bin` followed by `file`, `gunzip`, `bunzip2`, and `tar -xf` in `/tmp` | Reversing the hex dump in a writable temporary directory and checking each step with `file` showed which decompression tool to run next. |

## The script
`scripts/bandit.sh <level>` connects to `bandit<level>@bandit.labs.overthewire.org` over SSH on port `2220`.

It runs three validation checks before connecting:
1. **Argument count (`[ $# -ne 1 ]`):** ensures exactly one argument is passed.
2. **Digits only (`[[ ! "$1" =~ ^[0-9]+$ ]]`):** rejects text or flags so invalid usernames are never formed.
3. **Level range (`0–12`):** ensures the level number stays within the completed range.

On any invalid input, the script prints an error message to `stderr` (`>&2`) and exits with code `1`. It replaces the repetitive `ssh banditN@bandit.labs.overthewire.org -p 2220` command typed at every level.

## What did not work the first time
On level `1 → 2`, I ran `cat -` to read the file named `-`, and the terminal simply hung waiting for input instead of printing the password. I learned that `-` is a special argument telling `cat` to read from `stdin`, so I pressed `Ctrl+C` and used `cat ./-` to pass it as a normal relative file path.

## Evidence
- [evidence/script-run-level-5.txt](evidence/script-run-level-5.txt) — script connecting as `bandit5`
- [evidence/script-run-no-argument.txt](evidence/script-run-no-argument.txt) — refusal message and exit code `1`
- [evidence/shellcheck-clean.txt](evidence/shellcheck-clean.txt) — `shellcheck` run with zero findings
