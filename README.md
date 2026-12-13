# ko-ime

macOS에서 Caps Lock 한영전환이 늦거나 씹히는 문제를 없애는 작은 설정 모음입니다.
별도 앱 없이 macOS 기본 도구(`hidutil`, `launchd`)만 씁니다.

## 왜 느린가

macOS는 Caps Lock을 "짧게 누르면 한영전환, 길게 누르면 대문자 고정"으로 구분합니다.
이 구분 때문에 입력을 바로 처리하지 않아서, 빠르게 치면 전환이 늦거나 누락됩니다.

## 어떻게 고치나

1. Caps Lock(과 오른쪽 Command)을 F18로 리매핑합니다.
2. F18을 "이전 입력 소스 선택" 단축키로 지정합니다.

F18은 일반 키라서 누르는 즉시 전환됩니다.

## 설치

Homebrew:

```sh
brew install seongilp/tap/ko-ime
brew services start ko-ime
```

또는 저장소를 받아 직접 설치:

```sh
git clone https://github.com/seongilp/ko-ime.git
cd ko-ime
./install.sh
```

두 방법 중 하나만 쓰세요. 그다음 단축키를 한 번만 직접 지정합니다.

1. 시스템 설정 > 키보드 > 키보드 단축키 > 입력 소스
2. "이전 입력 소스 선택"을 더블클릭
3. Caps Lock을 누름 (F18로 표시됨)

`install.sh`가 하는 일:

- `bin/ko-ime-keymap`을 `~/.local/bin/`에 복사
- `~/Library/LaunchAgents/local.ko-ime.keymap.plist`를 만들어 등록
  (로그인 시 한 번, 이후 60초마다 리매핑 재적용)

60초마다 재적용하는 이유: `hidutil` 리매핑은 재부팅하면 사라지고,
켜 둔 상태에서도 어느 순간 풀려 있는 경우가 있었습니다.

## 달라지는 점

- Caps Lock으로 대문자 고정을 할 수 없습니다. 대문자는 Shift로 입력합니다.
- 오른쪽 Command도 한영전환 키가 됩니다. 원치 않으면 `bin/ko-ime-keymap`에서 해당 줄을 지우세요.
- "이전 입력 소스"는 직전에 쓴 두 입력 소스 사이만 오갑니다.
  입력 소스가 셋 이상이면 나머지는 Ctrl+Option+Space나 메뉴 막대에서 고릅니다.

## 그래도 멈칫할 때

연속으로 전환할 때 살짝 멈칫한다면, 커서 옆 입력 소스 표시를 그리는
`CursorUIViewService`가 오래 떠 있어서일 수 있습니다.
제 경우 64일째 떠 있던 이 프로세스를 재시작하니 멈칫이 사라졌습니다.

```sh
killall -9 CursorUIViewService
```

다음 전환 때 시스템이 자동으로 다시 띄웁니다.

## 확인과 제거

현재 리매핑 확인:

```sh
hidutil property --get UserKeyMapping
```

제거:

```sh
# Homebrew로 설치한 경우
brew services stop ko-ime
brew uninstall ko-ime
hidutil property --set '{"UserKeyMapping":[]}'

# install.sh로 설치한 경우
./uninstall.sh
```

두 경우 모두 `hidutil` 리매핑을 통째로 비웁니다. 다른 리매핑을 함께 쓰고 있다면 주의하세요.

## 환경

macOS 27.0.1, 내장 키보드와 블루투스 Magic Keyboard에서 확인했습니다.

## 라이선스

[MIT](LICENSE)
