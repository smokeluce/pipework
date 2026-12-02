#!/bin/bash
# Cross-publishes Pipework for Linux or Windows from any machine with the .NET SDK.
# Usage: ./build-cross.sh linux | win
set -euo pipefail
cd "$(dirname "$0")"
case "${1:-}" in
  linux) RID=linux-x64 ;;
  win)   RID=win-x64 ;;
  *) echo "usage: ./build-cross.sh linux|win"; exit 1 ;;
esac
VERSION=$(grep -o 'AppVersion = "[^"]*"' Views/MainWindow.cs | cut -d'"' -f2)
NAME="Pipework-$RID"
OUT="dist/$NAME"
rm -rf "$OUT" "publish-$RID"
mkdir -p dist
echo "Publishing Pipework v$VERSION for $RID"
dotnet publish -c Release -r "$RID" --self-contained true -o "publish-$RID" --nologo -v quiet
mkdir -p "$OUT"
cp -R "publish-$RID/"* "$OUT/"
cp Assets/pipework-icon.png "$OUT/"
if [ "$RID" = "linux-x64" ]; then
  chmod +x "$OUT/Pipework"
  ARCHIVE="dist/Pipework-v${VERSION}-linux-x64.tar.gz"
  tar -czf "$ARCHIVE" -C dist "$NAME"
else
  ARCHIVE="dist/Pipework-v${VERSION}-windows-x64.zip"
  rm -f "$ARCHIVE"
  (cd dist && zip -qr "../$ARCHIVE" "$NAME")
fi
echo "Built $ARCHIVE ($(du -h "$ARCHIVE" | cut -f1))"
