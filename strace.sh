#!/bin/sh
# Runs git add, git commit and git push under strace on a clone of hesoyamTM/os.
# push goes to a copy of the repository served by a local git daemon, not to GitHub.
set -eu

mkdir -p logs
LOGS=$PWD/logs
export HOME=$(mktemp -d)
cd "$HOME"
git config --global user.name "Lab 1"
git config --global user.email lab1@example.com

git clone -q --bare https://github.com/hesoyamTM/os.git server.git
git daemon --base-path="$HOME" --export-all --enable=receive-pack --detach --pid-file=pid
trap 'kill $(cat "$HOME/pid"); rm -rf "$HOME"' EXIT
sleep 1
git clone -q git://127.0.0.1/server.git os
cd os
echo "line for the test" >> file.txt

# -f: follow child processes, -y: print file names next to descriptors
strace -f -y -s 80 -o "$LOGS/add.log"    git add file.txt
strace -f -y -s 80 -o "$LOGS/commit.log" git commit -m "test commit"
strace -f -y -s 80 -o "$LOGS/push.log"   git push origin main

# Number of calls of each kind
cd "$LOGS"
for n in add commit push; do
  sed -E 's/^[0-9]+ +//' $n.log | grep -oE '^[a-z_0-9]+\(' | tr -d '(' |
    sort | uniq -c | sort -rn > $n.count
  echo "--- git $n"; cat $n.count
done
