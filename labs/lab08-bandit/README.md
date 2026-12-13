# Lab 8 — Bandit 0–12, and my first bash script
Aisulu Serikbayeva · Date: 13.12.2026

## Levels

| Level | Command | Reasoning |
| :--- | :--- | :--- |
| `0 → 1` | `cat readme` | The level instructions state the password is in a file named `readme` in the home directory, and `ls` confirmed its presence. |
| `1 → 2` | `cat ./-` | Passing `-` alone tells `cat` to read from standard input, so prefixing `./` forces the shell to pass it as a file path. |
| `2 → 3` | `cat -- "--spaces in this filename--"` | Double quotes prevent word splitting on spaces, and `--` stops `cat` from parsing the leading dashes as flags. |
| `3 → 4` | `cat inhere/...Hiding-From-You` | Listing `inhere` with `ls -la` revealed a hidden dotfile that a standard `ls` omits, allowing `cat` to read it. |
| `4 → 5` | `file inhere/*` and `cat inhere/-file07` | Running `file` on every entry inside `inhere/` identified `-file07` as the only ASCII text file among raw data files. |
| `5 → 6` | `find inhere -type f -size 1033c ! -executable -exec cat {} +` | Filtering the `inhere` tree by exact byte size (`1033c`) and non-executable permissions isolated the single matching file. |
| `6 → 7` | `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null` and `cat /var/lib/dpkg/info/bandit7.password` | Searching from `/` by owner, group, and 33-byte size while discarding permission errors (`2>/dev/null`) located the target file. |
| `7 → 8` | `grep "millionth" data.txt` | Searching `data.txt` with `grep` extracted the single line containing the keyword `millionth` out of thousands of entries. |
| `8 → 9` | `sort data.txt \| uniq -u` | Because `uniq -u` only checks adjacent lines, sorting `data.txt` first grouped duplicates together and left the one unique line. |
| `9 → 10` | `strings data.txt \| grep "=="` | `data.txt` is mostly binary data, so `strings` extracted readable text sequences and `grep` matched the lines preceded by `=` characters. |
| `10 → 11` | `base64 -d data.txt` | The goal specifies that the file holds Base64-encoded text, so `base64 -d` decoded `data.txt` back into the plain-text password. |
| `11 → 12` | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | Translating both halves of the uppercase and lowercase Latin alphabet by 13 positions in `tr` reversed the ROT13 substitution. |
| `12 → 13` | `xxd -r data.txt > data.bin` followed by `file`, `gunzip`, `bunzip2`, and `tar -xf` in `/tmp` | Reversing the hex dump in a writable temporary directory and checking each stage with `file` showed the exact compression layers to unpack. |

## The script
`scripts/bandit.sh` automates the repetitive `ssh bandit<N>@bandit.labs.overthewire.org -p 2220` command used to connect to each level. It is invoked as `./scripts/bandit.sh <level>`.

The script validates input with three checks before opening an SSH connection:
1. **Argument count (`$# -ne 1`):** ensures exactly one argument is passed, printing a usage hint to `stderr` (`>&2`) and exiting with status `1` otherwise. 2. **Numeric format (`^[0-9]+$`):** rejects text or flags so invalid usernames like `banditabc` are never constructed.
3. **Level range (`0–12`):** verifies the number falls within the completed Bandit range and exits with a clear error message if out of bounds.

## What did not work the first time
On level `6 → 7`, running `find / -user bandit7 -group bandit6 -size 33c` without redirecting standard error flooded the terminal with hundreds of `Permission denied` lines across system directories, hiding the actual result. Adding `2>/dev/null` filtered out `stderr` and left only the path `/var/lib/dpkg/info/bandit7.password` visible.

## Evidence
- [evidence/script-run-level-5.txt](evidence/script-run-level-5.txt) — live execution of `./scripts/bandit.sh 5` connecting as `bandit5`
- [evidence/script-run-no-argument.txt](evidence/script-run-no-argument.txt) — refusal message on `stderr` and non-zero exit code when called without arguments
- [evidence/shellcheck-clean.txt](evidence/shellcheck-clean.txt) — `shellcheck` output confirming zero warnings and exit code `0`
