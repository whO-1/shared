#!/usr/bin/env bash
# Run the tests. Run by CI (whO-1/shared build-test.yml) after ci/build.sh,
# from the repository root, on Ubuntu. A non-zero exit code fails the check.
# Every project keeps this file, even with no tests yet.
#
# Replace the line below with your tests, for example:
#   python -m pytest -q
#   npm test
#   dotnet test --no-build --configuration Release
set -euo pipefail

echo "No tests yet - edit ci/test.sh"
