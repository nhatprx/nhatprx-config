#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VSCODE_USER_DIR="$HOME/Library/Application Support/Code/User"
FONTS_DIR="$HOME/Library/Fonts"
BIN_DIR="$HOME/.local/bin"

INSTALL_EXTENSIONS=false
for arg in "$@"; do
  case "$arg" in
    --with-extensions) INSTALL_EXTENSIONS=true ;;
  esac
done

echo "==> 1. Cài đặt font JetBrains Mono..."
mkdir -p "$FONTS_DIR"
cp -f "$SCRIPT_DIR"/fonts/*.ttf "$FONTS_DIR/"

echo "==> 2. Áp dụng settings.json và keybindings.json..."
mkdir -p "$VSCODE_USER_DIR"
[ -f "$VSCODE_USER_DIR/settings.json" ] && cp "$VSCODE_USER_DIR/settings.json" "$VSCODE_USER_DIR/settings.json.bak"
[ -f "$VSCODE_USER_DIR/keybindings.json" ] && cp "$VSCODE_USER_DIR/keybindings.json" "$VSCODE_USER_DIR/keybindings.json.bak"
cp -f "$SCRIPT_DIR/vscode/settings.json" "$VSCODE_USER_DIR/settings.json"
cp -f "$SCRIPT_DIR/vscode/keybindings.json" "$VSCODE_USER_DIR/keybindings.json"

echo "==> 3. Tìm ứng dụng VS Code trên macOS..."
APP_PATH=""
if [ -d "/Applications/Code.app" ]; then
  APP_PATH="/Applications/Code.app"
elif [ -d "/Applications/Visual Studio Code.app" ]; then
  echo "    Đổi tên /Applications/Visual Studio Code.app -> /Applications/Code.app"
  mv "/Applications/Visual Studio Code.app" "/Applications/Code.app"
  APP_PATH="/Applications/Code.app"
fi

if [ -n "$APP_PATH" ]; then
  echo "==> 4. Áp dụng logo watermark..."
  for TARGET_DIR in \
    "$APP_PATH/Contents/Resources/app/out/media" \
    "$APP_PATH/Contents/Resources/app/out/vs/workbench/browser/parts/editor/media"
  do
    if [ -d "$TARGET_DIR" ]; then
      mkdir -p "$TARGET_DIR/letterpress-backup"
      for f in letterpress-dark.svg letterpress-light.svg letterpress-hcDark.svg letterpress-hcLight.svg; do
        [ ! -f "$TARGET_DIR/letterpress-backup/$f" ] && [ -f "$TARGET_DIR/$f" ] && cp "$TARGET_DIR/$f" "$TARGET_DIR/letterpress-backup/$f"
        cp -f "$SCRIPT_DIR/assets/watermark/$f" "$TARGET_DIR/$f"
      done
    fi
  done

  echo "==> 5. Đổi tên hiển thị menu thành 'Code' trong product.json..."
  PRODUCT_JSON="$APP_PATH/Contents/Resources/app/product.json"
  if [ -f "$PRODUCT_JSON" ]; then
    [ ! -f "$PRODUCT_JSON.bak" ] && cp "$PRODUCT_JSON" "$PRODUCT_JSON.bak"
    python3 - "$PRODUCT_JSON" << 'PYEOF'
import json, sys
path = sys.argv[1]
data = json.load(open(path))
data["nameShort"] = "Code"
data["nameLong"] = "Code"
json.dump(data, open(path, "w"), indent="\t")
PYEOF
  fi

  echo "==> 7. Cập nhật nhãn Dock thành 'Code' (nếu có)..."
  python3 - << 'PYEOF'
import plistlib, os
dock_plist = os.path.expanduser("~/Library/Preferences/com.apple.dock.plist")
if os.path.exists(dock_plist):
    with open(dock_plist, "rb") as f:
        data = plistlib.load(f)
    changed = False
    for item in data.get("persistent-apps", []):
        td = item.get("tile-data", {})
        if td.get("bundle-identifier") == "com.microsoft.VSCode":
            td["file-label"] = "Code"
            if "file-data" in td and "_CFURLString" in td["file-data"]:
                td["file-data"]["_CFURLString"] = "file:///Applications/Code.app/"
            changed = True
    if changed:
        with open(dock_plist, "wb") as f:
            plistlib.dump(data, f, fmt=plistlib.FMT_BINARY)
PYEOF
  killall Dock 2>/dev/null || true
else
  echo "⚠️  Không tìm thấy Code.app hoặc Visual Studio Code.app trong /Applications — bỏ qua bước patch app."
fi

echo "==> 8. Biên dịch tool auto-English IME (~/.local/bin/ime-ctrl)..."
mkdir -p "$BIN_DIR"
if command -v swiftc >/dev/null 2>&1; then
  swiftc -O "$SCRIPT_DIR/zsh/ime_ctrl.swift" -o "$BIN_DIR/ime-ctrl"
else
  echo "⚠️  Chưa có swiftc (Xcode Command Line Tools) — bỏ qua bước biên dịch ime-ctrl."
fi

echo "==> 8b. Cài profile màu 'Claude' cho macOS Terminal.app..."
if command -v swift >/dev/null 2>&1; then
  PROFILE_DIR="$(mktemp -d)"
  swift "$SCRIPT_DIR/terminal/make_profile.swift" "$PROFILE_DIR/Claude.terminal" >/dev/null
  python3 - "$PROFILE_DIR/Claude.terminal" << 'PYEOF'
import plistlib, subprocess, sys
profile = plistlib.load(open(sys.argv[1], "rb"))
domain = "com.apple.Terminal"
raw = subprocess.run(["defaults", "export", domain, "-"], capture_output=True).stdout
prefs = plistlib.loads(raw) if raw else {}
prefs.setdefault("Window Settings", {})["Claude"] = profile
prefs["Default Window Settings"] = "Claude"
prefs["Startup Window Settings"] = "Claude"
subprocess.run(["defaults", "import", domain, "-"], input=plistlib.dumps(prefs), check=True)
PYEOF
  if pgrep -xq Terminal; then
    # Terminal đang chạy sẽ không thấy profile ghi qua defaults: cho Terminal tự import file.
    open -a Terminal "$PROFILE_DIR/Claude.terminal"
    for _ in 1 2 3 4 5 6 7 8 9 10; do
      osascript -e 'tell application "Terminal" to get settings set "Claude"' >/dev/null 2>&1 && break
      sleep 0.5
    done
    osascript -e 'tell application "Terminal" to set default settings to settings set "Claude"' \
              -e 'tell application "Terminal" to set startup settings to settings set "Claude"' \
              -e 'tell application "Terminal" to repeat with w in windows
                    repeat with t in tabs of w
                      set current settings of t to settings set "Claude"
                    end repeat
                  end repeat' >/dev/null 2>&1 || true
  fi
  rm -rf "$PROFILE_DIR"
else
  echo "⚠️  Chưa có swift — bỏ qua bước tạo profile Terminal.app."
fi

echo "==> 9. Cập nhật ~/.zshrc..."
ZSHRC="$HOME/.zshrc"
touch "$ZSHRC"
python3 - "$ZSHRC" "$SCRIPT_DIR/zsh/zshrc-snippet.zsh" << 'PYEOF'
import sys, re
zshrc_path, snippet_path = sys.argv[1], sys.argv[2]
zshrc = open(zshrc_path).read()
snippet = open(snippet_path).read().strip()
start = "# >>> nhatprx-vscode-config >>>"
end = "# <<< nhatprx-vscode-config <<<"
block = f"{start}\n{snippet}\n{end}"
pattern = re.compile(re.escape(start) + r".*?" + re.escape(end), re.S)
if pattern.search(zshrc):
    zshrc = pattern.sub(lambda _: block, zshrc)
else:
    if zshrc and not zshrc.endswith("\n"):
        zshrc += "\n"
    zshrc += "\n" + block + "\n"
open(zshrc_path, "w").write(zshrc)
PYEOF

if [ "$INSTALL_EXTENSIONS" = true ]; then
  echo "==> 10. Cài đặt danh sách extensions..."
  CODE_CLI="${APP_PATH}/Contents/Resources/app/bin/code"
  if [ -x "$CODE_CLI" ]; then
    while IFS= read -r ext; do
      [ -n "$ext" ] && "$CODE_CLI" --install-extension "$ext" --force || true
    done < "$SCRIPT_DIR/vscode/extensions.txt"
    # Extension Pack for Java tự kéo theo extension Copilot này
    "$CODE_CLI" --uninstall-extension vscjava.migrate-java-to-azure || true
  else
    echo "⚠️  Không tìm thấy CLI code tại $CODE_CLI"
  fi
fi

echo ""
echo "✅ Hoàn tất! Hãy chạy:"
echo "   1. source ~/.zshrc"
echo "   2. Tắt hẳn Code (Cmd + Q) rồi mở lại để áp dụng toàn bộ giao diện & logo."
