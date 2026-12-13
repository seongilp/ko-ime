#!/bin/sh
# LaunchAgent와 스크립트를 제거하고 키 리매핑을 비운다.

set -eu

LABEL="local.ko-ime.keymap"
BIN_PATH="${HOME}/.local/bin/ko-ime-keymap"
AGENT_PATH="${HOME}/Library/LaunchAgents/${LABEL}.plist"

launchctl bootout "gui/$(id -u)/${LABEL}" 2>/dev/null || true
rm -f "${AGENT_PATH}" "${BIN_PATH}"

# 주의: hidutil로 건 다른 리매핑이 있었다면 함께 지워진다.
hidutil property --set '{"UserKeyMapping":[]}' >/dev/null

echo "제거 완료: 키 리매핑을 비웠습니다."
echo "'이전 입력 소스 선택' 단축키는 시스템 설정에서 원하는 키로 다시 지정하세요."
