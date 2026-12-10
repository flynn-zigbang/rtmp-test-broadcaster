#!/usr/bin/env bash
# =============================================================================
#  rtmpcast 설치 스크립트
#
#  설치만:
#    curl -fsSL https://raw.githubusercontent.com/flynn-zigbang/rtmp-test-broadcaster/main/install.sh | bash
#  설치 + 바로 송출:
#    curl -fsSL https://raw.githubusercontent.com/flynn-zigbang/rtmp-test-broadcaster/main/install.sh | bash -s -- rtmp://서버/live/키
#  설치 + 백그라운드 송출:
#    curl -fsSL https://raw.githubusercontent.com/flynn-zigbang/rtmp-test-broadcaster/main/install.sh | bash -s -- rtmp://서버/live/키 -d
# =============================================================================

# 스크립트 전체를 함수로 감싸 다운로드가 끝난 뒤에만 실행되도록 합니다 (curl | bash 안전장치).
rtb_install_main() {
  set -e
  local REPO="${RTB_REPO:-flynn-zigbang/rtmp-test-broadcaster}"
  local BRANCH="${RTB_BRANCH:-main}"
  local RAW="${RTB_RAW_BASE:-https://raw.githubusercontent.com/${REPO}/${BRANCH}}"
  local FALLBACK_VIDEO="https://convertico.com/samples/download.php?format=mp4&file=sample-mp4-vertical-1080x1920-9x16.mp4"
  local HOME_DIR="${RTB_HOME:-$HOME/.rtmp-test-broadcaster}"
  local BIN_DIR="$HOME/.local/bin"

  local G="" Y="" R="" B="" Z=""
  if [ -t 1 ]; then G=$'\033[32m'; Y=$'\033[33m'; R=$'\033[31m'; B=$'\033[1m'; Z=$'\033[0m'; fi

  echo "${B}== rtmpcast 설치 (ffmpeg 기반 RTMP 테스트 송출) ==${Z}"

  if ! command -v curl >/dev/null 2>&1; then
    echo "${R}curl이 필요합니다.${Z}"; return 1
  fi

  # 로컬(git clone)에서 ./install.sh 로 실행했는지 확인
  local SRC_DIR=""
  if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    [ -f "$SRC_DIR/rtmpcast" ] || SRC_DIR=""
  fi

  mkdir -p "$HOME_DIR/videos" "$BIN_DIR"

  # 1) rtmpcast 스크립트
  if [ -n "$SRC_DIR" ] && [ "$SRC_DIR" != "$HOME_DIR" ]; then
    cp "$SRC_DIR/rtmpcast" "$HOME_DIR/rtmpcast"
  elif [ -z "$SRC_DIR" ]; then
    echo "▸ rtmpcast 다운로드 중..."
    curl -fsSL -o "$HOME_DIR/rtmpcast.new" "$RAW/rtmpcast"
    mv "$HOME_DIR/rtmpcast.new" "$HOME_DIR/rtmpcast"
  fi
  chmod +x "$HOME_DIR/rtmpcast"

  # 2) 샘플 영상 (이미 있으면 건너뜀)
  if [ ! -f "$HOME_DIR/videos/sample.mp4" ]; then
    if [ -n "$SRC_DIR" ] && [ -f "$SRC_DIR/videos/sample.mp4" ]; then
      cp "$SRC_DIR/videos/sample.mp4" "$HOME_DIR/videos/sample.mp4"
    else
      echo "▸ 샘플 영상 다운로드 중..."
      curl -fsSL -o "$HOME_DIR/videos/sample.mp4.part" "$RAW/videos/sample.mp4" ||
        curl -fsSL -o "$HOME_DIR/videos/sample.mp4.part" "$FALLBACK_VIDEO"
      mv "$HOME_DIR/videos/sample.mp4.part" "$HOME_DIR/videos/sample.mp4"
    fi
  fi

  # 3) rtmpcast 명령 등록 (~/.local/bin)
  ln -sf "$HOME_DIR/rtmpcast" "$BIN_DIR/rtmpcast"
  case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *)
      local rc added=0
      for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
        if [ -f "$rc" ] && ! grep -q '# rtmpcast PATH' "$rc"; then
          echo 'export PATH="$HOME/.local/bin:$PATH"  # rtmpcast PATH' >> "$rc"; added=1
        fi
      done
      if [ "$added" = 0 ] && [ ! -f "$HOME/.zshrc" ] && [ ! -f "$HOME/.bashrc" ]; then
        rc="$HOME/.bashrc"; [ "$(uname -s)" = Darwin ] && rc="$HOME/.zshrc"
        echo 'export PATH="$HOME/.local/bin:$PATH"  # rtmpcast PATH' >> "$rc"
      fi
      echo "${Y}!${Z} 새 터미널부터 'rtmpcast' 명령을 바로 쓸 수 있습니다. (지금 터미널: export PATH=\"\$HOME/.local/bin:\$PATH\")"
      ;;
  esac

  # 4) 의존성(ffmpeg 등) 확인 및 자동 설치
  RTB_HOME="$HOME_DIR" "$HOME_DIR/rtmpcast" install-deps

  echo "${G}✔ 설치 완료${Z}: $HOME_DIR  (명령: rtmpcast)"
  echo

  # 5) RTMP URL이 주어졌으면 바로 송출 시작
  if [ $# -gt 0 ]; then
    set +e
    RTB_HOME="$HOME_DIR" exec "$HOME_DIR/rtmpcast" start "$@"
  else
    echo "송출하려면:"
    echo "  rtmpcast start rtmp://서버주소/live/스트림키        # 포그라운드 (Ctrl+C 종료)"
    echo "  rtmpcast start rtmp://서버주소/live/스트림키 -d     # 백그라운드"
    echo "  rtmpcast help                                        # 전체 명령"
  fi
}

rtb_install_main "$@"
