#!/usr/bin/env bash
# Runs the tests with coverage and prints a per-file summary.
# Requires lcov (`sudo apt install lcov` / `brew install lcov`) for the
# HTML report; the summary works without it.
set -euo pipefail
cd "$(dirname "$0")/.."

flutter test --coverage "$@"
if command -v lcov >/dev/null; then
  # Generated files are not our code; drop them from the report.
  lcov --remove coverage/lcov.info '*.g.dart' '*.freezed.dart' -o coverage/lcov.filtered.info --quiet
  lcov --list coverage/lcov.filtered.info
  if command -v genhtml >/dev/null; then
    genhtml coverage/lcov.filtered.info -o coverage/html --quiet
    echo "HTML report: coverage/html/index.html"
  fi
else
  echo "lcov not installed; raw data in coverage/lcov.info"
fi
