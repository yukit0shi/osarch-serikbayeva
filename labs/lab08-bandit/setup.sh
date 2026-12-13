#!/usr/bin/env bash
mkdir -p evidence
sed -i 's/\r$//' scripts/bandit.sh
chmod +x scripts/bandit.sh
command -v shellcheck >/dev/null || (sudo apt-get update && sudo apt-get install -y shellcheck)
{ echo '$ ./scripts/bandit.sh'; ./scripts/bandit.sh; echo "exit code: $?"; } > evidence/script-run-no-argument.txt 2>&1
{ echo '$ shellcheck scripts/bandit.sh'; shellcheck scripts/bandit.sh; echo "exit code: $?"; } > evidence/shellcheck-clean.txt 2>&1
rm -f setup.sh
echo "GOTOVO!"
