#!/bin/bash
#
# Run shellcheck on every tracked shell script. A script, not a list in the push
# checks, so a new *.sh is checked without editing the list.
set -euo pipefail
cd "$(dirname "$0")/.."
git ls-files -z '*.sh' | xargs -0 shellcheck -x
