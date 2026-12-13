#!/bin/bash
# Double-click in Finder to build a release Browser Router.app into dist/.
cd "$(dirname "$0")" || exit 1

if ./build.sh "$@"; then
  echo
  echo "Build succeeded. Opening the dist folder..."
  open dist
else
  echo
  echo "Build FAILED. See the output above."
fi

echo
read -n 1 -s -r -p "Press any key to close this window."
echo
