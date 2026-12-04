#!/usr/bin/env bash
set -euo pipefail

fail=0
check() {
  local ok="$1"
  local label="$2"
  if [[ "$ok" == "true" ]]; then
    echo "PASS: $label"
  else
    echo "FAIL: $label"
    fail=1
  fi
}

check "$([[ -f Cargo.toml && -f src/main.rs && -f src/lib.rs && -f tests/basic.rs ]] && echo true || echo false)" "project files"
check "$([[ -f .github/agents/build-engineer.agent.md ]] && echo true || echo false)" "build-engineer agent"
check "$([[ -f .gitignore ]] && grep -Fxq 'target/' .gitignore && grep -Fxq '**/*.rs.bk' .gitignore && echo true || echo false)" ".gitignore entries"
check "$([[ -f .github/workflows/ci.yml ]] && grep -Fq 'ubuntu-latest' .github/workflows/ci.yml && grep -Fq 'windows-latest' .github/workflows/ci.yml && grep -Fq 'macos-latest' .github/workflows/ci.yml && echo true || echo false)" "three-platform CI matrix"
check "$([[ -f .github/workflows/ci.yml ]] && ! grep -Eq 'cargo (build|test)' .github/workflows/ci.yml && echo true || echo false)" "CI invokes scripts only"
check "$([[ -f ci.sh && -f ci.ps1 && -f scripts/check.ps1 ]] && echo true || echo false)" "build and check scripts"

exit "$fail"
