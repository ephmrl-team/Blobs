#!/usr/bin/env bash
# Repo-level static security checks from AGENTS.md.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

fail=0

check() { # description, pattern, paths...
  local description="$1" pattern="$2"
  shift 2
  local hits
  hits=$(grep -rnE --include='*.swift' --include='*.m' --include='*.h' -- "$pattern" "$@" 2>/dev/null)
  if [ -n "$hits" ]; then
    echo "SECURITY CHECK FAILED: $description"
    echo "$hits"
    fail=1
  fi
}

check "print() in library code"                  '\bprint\('                     Sources
check "NSLog in library code"                    '\bNSLog\('                     Sources
check "arbitrary loads / ATS exceptions"         'NSAllowsArbitraryLoads|NSExceptionDomains' Sources Package.swift
check "force try / force cast in library code"   'try!|[^a-zA-Z]as!\s'           Sources
check "secrets-looking literals"                 '(api[_-]?key|secret|token|password)[[:space:]]*[:=][[:space:]]*"[^"]+"' Sources

exit $fail
