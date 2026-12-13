#!/bin/sh
# 리매핑 스크립트를 설치하고, 로그인 시 + 60초마다 재적용하는 LaunchAgent를 등록한다.

set -eu

LABEL="local.ko-ime.keymap"
REAPPLY_INTERVAL_SECONDS=60

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
BIN_DIR="${HOME}/.local/bin"
BIN_PATH="${BIN_DIR}/ko-ime-keymap"
AGENT_DIR="${HOME}/Library/LaunchAgents"
AGENT_PATH="${AGENT_DIR}/${LABEL}.plist"
DOMAIN="gui/$(id -u)"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "macOS에서만 동작합니다." >&2
  exit 1
fi

mkdir -p "${BIN_DIR}" "${AGENT_DIR}"
install -m 755 "${REPO_DIR}/bin/ko-ime-keymap" "${BIN_PATH}"

cat > "${AGENT_PATH}" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>${LABEL}</string>
    <key>ProgramArguments</key>
    <array>
        <string>${BIN_PATH}</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>StartInterval</key>
    <integer>${REAPPLY_INTERVAL_SECONDS}</integer>
    <key>StandardOutPath</key>
    <string>/dev/null</string>
    <key>StandardErrorPath</key>
    <string>/dev/null</string>
</dict>
</plist>
EOF

plutil -lint "${AGENT_PATH}" >/dev/null

# 이미 등록돼 있으면 내렸다가 다시 올린다.
launchctl bootout "${DOMAIN}/${LABEL}" 2>/dev/null || true
launchctl bootstrap "${DOMAIN}" "${AGENT_PATH}"

"${BIN_PATH}"

echo "설치 완료: Caps Lock / 오른쪽 Command → F18"
echo "남은 단계: 시스템 설정 > 키보드 > 키보드 단축키 > 입력 소스에서"
echo "  '이전 입력 소스 선택'을 더블클릭한 뒤 Caps Lock을 눌러 F18로 지정하세요."
