#!/bin/bash
# ============================================
# web 컨테이너를 항상 N개(기본 3개)로 유지하는 감시 스크립트
# 사용법: ./keep-web-3.sh [원하는_개수] [확인_간격(초)]
# 중지: Ctrl + C
# ============================================

cd "$(dirname "$0")/../guestbook" || exit 1   # compose.yaml이 있는 폴더로 이동

DESIRED=${1:-3}     # 원하는 web 개수 (기본 3)
INTERVAL=${2:-5}    # 확인 간격 (기본 5초)

echo "web=$DESIRED 유지 시작 (${INTERVAL}초마다 확인, 종료: Ctrl+C)"

while true; do
	# 지금 실행 중인(running) web 컨테이너 ID를 세기
	RUNNING=$(docker compose ps --status running -q web | wc -l)

	if [ "$RUNNING" -lt "$DESIRED" ]; then
		echo "$(date '+%Y-%m-%d %H:%M:%S') web ${RUNNING}/${DESIRED} → 복구 시도"
		# 이미 떠 있는 컨테이너는 그대로 두고, 부족한 만큼만 다시 띄움
		docker compose up -d --scale web="$DESIRED" --no-recreate \
			|| echo "복구 실패 (다음 확인 때 다시 시도)"
	fi

	sleep "$INTERVAL"
done
