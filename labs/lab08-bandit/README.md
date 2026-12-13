# Lab 8 — Bandit 0–12, and my first bash script
Aisulu S · Date: 13.12.2026

## Levels

| Level | Command | Reasoning |
| :--- | :--- | :--- |
| `0 → 1` | `cat readme` | Running `ls` showed a single regular file named `readme` in the home directory as described in the level goal, so `cat` printed the password directly. |
| `1 → 2` | `cat ./-` | A bare `-` tells `cat` to read from keyboard input (`stdin`), so giving the relative path `./-` forced it to open the file named `-` instead. |
| `2 → 3` | `cat -- "--spaces in this filename--"` | Double quotes keep the spaces together as one argument, and `--` stops `cat` from treating the leading dashes as command flags. |
| `3 → 4` | `cat inhere/...Hiding-From-You` | Listing `inhere/` with `ls -la` uncovered a hidden dotfile omitted by plain `ls`, allowing `cat` to read it. |
| `4 → 5` | `file inhere/*` and `cat inhere/-file07` | Checking every entry in `inhere/` with `file` identified `-file07` as the only ASCII text file among raw binary data files. |
| `5 → 6` | `find inhere -type f -size 1033c ! -executable -exec cat {} +` | Filtering `inhere/` by exact byte size (`1033c`) and non-executable permissions isolated the single matching file. |
| `6 → 7` | `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null` and `cat /var/lib/dpkg/info/bandit7.password` | Searching the filesystem by owner, group, and 33-byte size while hiding permission errors (`2>/dev/null`) located the target file. |
| `7 → 8` | `grep "millionth" data.txt` | Filtering `data.txt` with `grep` extracted the single line containing the keyword `millionth` out of thousands of lines. |
| `8 → 9` | `sort data.txt \| uniq -u` | Because `uniq -u` only compares adjacent lines, sorting `data.txt` first grouped duplicates together and left the one unique line. |
| `9 → 10` | `strings data.txt \| grep "=="` | Since `data.txt` is mostly binary data, `strings` extracted readable text sequences and `grep` matched the line preceded by `=` signs. |
| `10 → 11` | `base64 -d data.txt` | The level goal specifies Base64-encoded text, so `base64 -d` decoded `data.txt` back into the plain-text password. |
| `11 → 12` | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | Shifting both halves of the uppercase and lowercase Latin alphabet by 13 positions in `tr` reversed the ROT13 cipher. |
| `12 → 13` | `cd "$(mktemp -d)" && cp ~/data.txt . && xxd -r data.txt > data.bin`, then `file`, `mv` (`.gz`/`.bz2`), `gunzip`, `bunzip2`, `tar -xf` | Created a writable folder with `mktemp -d`, reversed the hex dump with `xxd -r`, and checked each stage with `file` while adding `.gz` or `.bz2` suffixes before decompressing. |

## The script
`scripts/bandit.sh <level>` connects to `bandit<level>@bandit.labs.overthewire.org` over SSH on port `2220`. It replaces the repetitive `ssh banditN@bandit.labs.overthewire.org -p 2220` command used at every level.

The script runs three validation checks before calling `ssh`, printing an error to `stderr` (`>&2`) and exiting with code `1` if any check fails:
1. **Argument count (`[ $# -ne 1 ]`):** ensures `ssh` never receives an empty username or unexpected extra parameters.
2. **Digits only (`[[ ! "$1" =~ ^[0-9]+$ ]]`):** prevents constructing invalid usernames like `banditabc` or passing an SSH flag instead of a level number.
3. **Level range (`0–12`):** restricts connections to the levels actually solved (`0–12`), for which passwords are known.

## What did not work the first time
On level `1 → 2`, running `cat -` caused the terminal to hang waiting for input instead of printing the file contents. I realized that `-` tells `cat` to read from `stdin`, so I pressed `Ctrl+C` and used `cat ./-` to pass it as a normal relative file path.

## Evidence
- [evidence/script-run-level-5.txt](evidence/script-run-level-5.txt) — script connecting as `bandit5`
- [evidence/script-run-no-argument.txt](evidence/script-run-no-argument.txt) — refusal message and exit code `1`
- [evidence/shellcheck-clean.txt](evidence/shellcheck-clean.txt) — `shellcheck` run with zero findings
