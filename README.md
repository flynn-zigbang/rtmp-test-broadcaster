# rtmp-test-broadcaster (`rtmpcast`)

**OBS 설치 없이, 명령어 한 줄로 RTMP 테스트 방송을 송출하는 도구입니다.** (사내 테스트용)

- `ffmpeg` 하나로 동작합니다. ffmpeg이 없으면 **자동으로 설치**합니다.
- 테스트용 샘플 영상(세로 1080x1920, 9:16)이 함께 설치되어 **설치 즉시 송출**됩니다.
- 송출 상태(연결, 송출시간, fps, 비트레이트, 속도, 드롭 프레임)가 **5초마다 로그로 출력**됩니다.
- **백그라운드 실행**, 상태 보기, 로그 보기, 종료 기능을 제공합니다.
- 서버가 끊기면 **5초 후 자동 재연결**합니다.

지원 환경: **macOS**, **Linux** (Ubuntu/Debian, Fedora/RHEL, Alpine, Arch 등), Windows는 **WSL** 권장

---

## 1. 바로 방송하기 (복사해서 실행)

터미널에 아래 한 줄을 붙여넣으세요. 설치가 끝나면 **RTMP 주소를 물어보는 프롬프트**가 나오고, 입력하면 바로 송출됩니다.

```bash
curl -fsSL https://raw.githubusercontent.com/flynn-zigbang/rtmp-test-broadcaster/main/install.sh | bash
```

```
✔ 설치 완료: /Users/me/.rtmp-test-broadcaster  (명령: rtmpcast)

송출할 RTMP 주소를 입력하세요.  (예: rtmp://서버주소/live/스트림키, 취소: Ctrl+C)
RTMP URL: rtmp://서버주소/live/스트림키
백그라운드로 실행할까요? (터미널을 닫아도 송출 유지) [y/N]: y
```

- 백그라운드 질문에 **엔터(N)** 를 누르면 포그라운드로 송출되며 상태 로그가 계속 출력됩니다 (`Ctrl+C`로 종료).
- **y** 를 누르면 백그라운드로 송출되며 터미널을 닫아도 계속됩니다.

이 한 줄이 하는 일:

1. `~/.rtmp-test-broadcaster/` 에 `rtmpcast` 스크립트와 샘플 영상 설치
2. `rtmpcast` 명령을 `~/.local/bin` 에 등록 (PATH 자동 추가)
3. `ffmpeg` 이 없으면 자동 설치 (macOS: Homebrew / Linux: apt·dnf·yum·apk·pacman·zypper / 실패 시 정적 빌드 다운로드)
4. `rtmpcast start` 실행 → RTMP 주소 입력 → 송출 시작

### 두 번째부터는 설치 없이

```bash
rtmpcast start
```

RTMP 주소를 다시 물어보며, **엔터만 누르면 이전에 입력한 주소**를 그대로 사용합니다.
(마지막 주소는 `~/.rtmp-test-broadcaster/last_url` 에 본인만 읽을 수 있게 저장됩니다)

프롬프트 없이 바로 실행하려면 주소를 직접 넘기면 됩니다.

```bash
rtmpcast start rtmp://서버주소/live/스트림키 -d
```

> 설치 명령을 다시 실행해도 안전합니다 (최신 스크립트로 갱신 후 `rtmpcast start` 실행).

### 송출 로그 예시

```
[2026-12-10 09:29:35] ▶ RTMP 서버에 연결 중... (시도 #1)
[2026-12-10 09:29:36] ✔ RTMP 서버 연결 성공 - 송출을 시작했습니다
[2026-12-10 09:29:41] ● LIVE | 송출시간 00:00:05 | frame 167 | fps 32.22 | 2589.4kbits/s | speed 1.08x | drop 0
[2026-12-10 09:29:46] ● LIVE | 송출시간 00:00:10 | frame 303 | fps 31.12 | 2621.2kbits/s | speed 1.04x | drop 0
[2026-12-10 09:30:05] ✖ 송출이 끊겼습니다 (ffmpeg 종료 코드 224). 5초 후 재연결합니다...
[2026-12-10 09:30:10] ▶ RTMP 서버에 연결 중... (시도 #2)
[2026-12-10 09:30:11] ✔ RTMP 서버 연결 성공 - 송출을 시작했습니다
```

- `speed` 가 **1.0x 근처**면 정상입니다. 1.0x보다 계속 낮으면 PC 성능/네트워크가 부족한 것입니다 (`--copy` 또는 `-b 1500k` 사용).
- 스트림 키는 로그에 앞 4글자만 표시되고 나머지는 `****` 로 가려집니다.

---

## 2. 명령어 정리

| 하고 싶은 것 | 명령어 |
|---|---|
| 송출 시작 (주소 입력 프롬프트) | `rtmpcast start` |
| 송출 시작 (포그라운드) | `rtmpcast start rtmp://서버/live/키` |
| 송출 시작 (백그라운드) | `rtmpcast start rtmp://서버/live/키 -d` |
| 상태 보기 | `rtmpcast status` |
| 로그 보기 (최근 50줄) | `rtmpcast logs` |
| 로그 실시간 보기 | `rtmpcast logs -f` (`Ctrl+C`는 로그 보기만 종료, 송출은 계속) |
| 송출 종료 | `rtmpcast stop` |
| 모든 송출 종료 | `rtmpcast stop --all` |
| 기본 영상 변경 | `rtmpcast set-video <파일 또는 URL>` |
| 환경 점검 | `rtmpcast doctor` |
| 업데이트 | `rtmpcast update` |
| 삭제 | `rtmpcast uninstall` |
| 도움말 | `rtmpcast help` |

> 설치 직후 같은 터미널에서 `rtmpcast: command not found` 가 나오면 새 터미널을 열거나
> `export PATH="$HOME/.local/bin:$PATH"` 를 실행하세요. (또는 `~/.rtmp-test-broadcaster/rtmpcast` 로 직접 실행)

### `start` 옵션

| 옵션 | 설명 |
|---|---|
| `-d`, `--bg` | 백그라운드 실행 |
| `-f`, `--file <영상>` | 이번 송출에만 사용할 영상 파일 |
| `-n`, `--name <이름>` | 송출 이름. 여러 개를 동시에 송출할 때 구분용 (기본: `default`) |
| `-b`, `--bitrate <값>` | 영상 비트레이트 (기본: `2500k`, 예: `1500k`, `4M`) |
| `-s`, `--scale <WxH>` | 해상도 변경 (예: `720x1280`) |
| `--clock` | 화면 좌상단에 현재 시각 표시 → 플레이어 화면과 비교해 **지연시간(latency) 측정**에 사용 |
| `--copy` | 재인코딩 없이 원본 그대로 전송 (CPU 사용 거의 없음) |
| `--once` | 반복 없이 영상을 1회만 재생하고 종료 (기본은 무한 반복) |
| `--no-retry` | 끊겼을 때 자동 재연결하지 않음 |

### 백그라운드 송출 관리 예시

```bash
rtmpcast start -d
```

```bash
rtmpcast status
```

```
[default] ● 송출 중  (PID 737, 실행시간 00:12:07)
    RTMP  : rtmp://서버주소/live/abcd****
    영상  : /Users/me/.rtmp-test-broadcaster/videos/sample.mp4 (무한반복, encode)
    최근  : [2026-12-10 09:30:04] ● LIVE | 송출시간 00:12:05 | frame 21766 | fps 30.0 | 2578.2kbits/s | speed 1.00x | drop 0
    로그  : /Users/me/.rtmp-test-broadcaster/logs/default.log
```

```bash
rtmpcast logs -f
```

```bash
rtmpcast stop
```

### 여러 방송 동시 송출

```bash
rtmpcast start rtmp://서버주소/live/key1 -d -n room1
```

```bash
rtmpcast start rtmp://서버주소/live/key2 -d -n room2 -f ~/Movies/other.mp4
```

```bash
rtmpcast status
```

```bash
rtmpcast stop -n room1
```

---

## 3. 영상 바꾸는 방법

기본 영상은 `videos/sample.mp4` (세로 1080x1920, 30fps, 10초, H.264/AAC)이며 무한 반복 송출됩니다.

### 방법 1) 기본 영상을 영구적으로 변경 — `set-video`

```bash
rtmpcast set-video ~/Movies/my-video.mp4
```

URL로 바로 받아서 지정할 수도 있습니다.

```bash
rtmpcast set-video https://example.com/video.mp4
```

영상은 `~/.rtmp-test-broadcaster/videos/` 로 복사되고, 이후 `rtmpcast start` 는 이 영상으로 송출합니다.

```bash
rtmpcast videos
```

샘플 영상으로 되돌리기:

```bash
rtmpcast set-video default
```

> 이미 송출 중인 방송에는 적용되지 않습니다. `rtmpcast stop` 후 다시 `start` 하세요.

### 방법 2) 이번 송출에만 다른 영상 사용 — `-f`

```bash
rtmpcast start rtmp://서버주소/live/스트림키 -f ~/Movies/my-video.mp4
```

### 방법 3) 팀 공용 기본 영상 자체를 교체 (저장소 수정)

이 저장소의 `videos/sample.mp4` 파일을 다른 영상으로 교체해서 커밋하면, 이후 새로 설치하는 사람은 그 영상을 받습니다.
이미 설치한 사람은 아래로 다시 받을 수 있습니다.

```bash
rm ~/.rtmp-test-broadcaster/videos/sample.mp4 && rtmpcast set-video default
```

### 영상 준비 팁

- mp4, mov, mkv, flv 등 ffmpeg이 읽을 수 있는 대부분의 형식을 사용할 수 있습니다 (기본 모드는 재인코딩하므로 코덱 무관).
- 가로 영상으로 테스트하려면 `-s 1280x720` 처럼 해상도를 지정하거나 가로 영상을 사용하세요.
- 테스트용 영상을 직접 만들 수도 있습니다 (컬러바 + 1kHz 비프음, 60초):

```bash
ffmpeg -f lavfi -i testsrc2=size=1280x720:rate=30 -f lavfi -i sine=frequency=1000 -t 60 -c:v libx264 -pix_fmt yuv420p -c:a aac ~/testbars.mp4
```

```bash
rtmpcast set-video ~/testbars.mp4
```

---

## 4. 송출 설정 (기본값)

| 항목 | 값 |
|---|---|
| 영상 코덱 | H.264 (libx264, `veryfast`, `zerolatency`), yuv420p |
| 영상 비트레이트 | 2500 kbps (CBR 성격, `-b` 로 변경) |
| 키프레임 간격 | 2초 (대부분의 라이브 서버 권장값) |
| 음성 | AAC 128 kbps, 44.1 kHz, 스테레오 |
| 컨테이너 | FLV over RTMP (`rtmps://` 도 지원) |
| 재생 | 실시간 속도(`-re`)로 무한 반복 |

ffmpeg에 libx264가 없는 경우(예: 일부 Fedora 기본 패키지) 자동으로 `--copy` 모드로 송출합니다.

---

## 5. 송출 확인 / 로컬 테스트

RTMP 서버가 아직 없다면, ffmpeg으로 임시 수신 서버를 띄워서 송출이 되는지 확인할 수 있습니다.

터미널 1 (수신 대기, 1회성):

```bash
ffmpeg -listen 1 -i rtmp://127.0.0.1:1935/live/test -f null -
```

터미널 2 (송출):

```bash
rtmpcast start rtmp://127.0.0.1:1935/live/test
```

실제 서버로 송출 중인 방송은 VLC(`미디어 → 네트워크 스트림 열기`)에 재생 URL을 넣거나, `ffplay` 로 확인할 수 있습니다.

```bash
ffplay rtmp://서버주소/live/스트림키
```

---

## 6. 문제 해결

| 증상 | 해결 |
|---|---|
| `Connection refused` | 서버 주소/포트(기본 1935) 확인, 서버가 켜져 있는지 확인 |
| `Input/output error`, `Broken pipe` 후 재연결 반복 | 앱 이름(`/live` 등)과 스트림 키 확인, 같은 키로 이미 송출 중인지 확인 |
| 도메인을 찾을 수 없음 | URL 오타 확인, 사내망/VPN 연결 확인 |
| `speed` 가 계속 1.0x 미만 | `--copy` 사용 또는 `-b 1500k -s 540x960` 으로 부하 줄이기 |
| ffmpeg 자동 설치 실패 | macOS: `brew install ffmpeg` / Ubuntu: `sudo apt install ffmpeg` 후 다시 실행 |
| `이미 실행 중입니다` | `rtmpcast stop` 후 다시 시작하거나 `-n 다른이름` 사용 |
| 상태 전체 점검 | `rtmpcast doctor` |

로그 파일 위치: `~/.rtmp-test-broadcaster/logs/<이름>.log`

---

## 7. git clone 으로 사용하기 (선택)

```bash
git clone https://github.com/flynn-zigbang/rtmp-test-broadcaster.git
```

```bash
cd rtmp-test-broadcaster && ./rtmpcast start rtmp://서버주소/live/스트림키
```

clone 한 폴더에서 직접 실행하면 그 폴더의 `videos/`, `logs/` 를 사용합니다. `./install.sh` 를 실행하면 홈 디렉터리에 설치됩니다.

---

## 8. 삭제

```bash
rtmpcast uninstall
```

`~/.rtmp-test-broadcaster` 와 `rtmpcast` 명령을 삭제합니다. (ffmpeg은 다른 프로그램도 쓸 수 있어 남겨둡니다)

---

## 파일 구성

```
.
├── install.sh        # 설치 스크립트 (curl | bash 용)
├── rtmpcast          # 송출 CLI (bash, macOS 기본 bash 3.2 호환)
└── videos/
    └── sample.mp4    # 기본 테스트 영상 (1080x1920 세로, 10초)
```

샘플 영상 출처: [convertico.com sample files](https://convertico.com/samples/download.php?format=mp4&file=sample-mp4-vertical-1080x1920-9x16.mp4)
