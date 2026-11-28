#!/bin/bash
#
# Run shellcheck on every tracked shell script. A script, not a list in the push
# checks, so a new *.sh is checked without editing the list. Only warnings and
# errors fail: info and style findings change between shellcheck versions.
set -euo pipefail
cd "$(dirname "$0")/.."
git ls-files -z '*.sh' | xargs -0 shellcheck -x --severity=warning
