#!/usr/bin/env bash
# Build the project. Run by CI (whO-1/shared build-test.yml) before ci/test.sh,
# from the repository root, on Ubuntu. Any failing command fails the build.
#
# Replace the line below with your build, for example:
#   pip install -r requirements.txt && python -m compileall -q .
#   npm ci && npm run build
#   dotnet build --configuration Release
set -euo pipefail

echo "No build step yet - edit ci/build.sh"
