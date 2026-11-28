#!/usr/bin/env bash
cd "$(dirname "${BASH_SOURCE[0]}")"
mkdir -p evidence
n="$1"
{
  echo "\$ bash ./evidence.sh $n   # $(uname -s), MySQL 8.4.9, $(date -Is)"
  bash ./evidence.sh "$n"
  echo "[exit code: $?]"
} > "evidence/fig$n.txt" 2>&1
cat "evidence/fig$n.txt"
