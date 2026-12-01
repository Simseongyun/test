# Week 07: 도커 컴포즈

## 1. 학습 목표
- 여러 컨테이너를 함께 띄우는 이유와 "컨테이너 하나 = 역할 하나" 원칙을 이해한다.
- 컨테이너끼리 **서비스 이름**으로 통신하는 원리를 설명한다.
- 볼륨의 필요성을 이해하고 `compose.yaml`을 작성한다.
- 환경 변수로 컨테이너 간 정보를 주입하고, 헬스체크로 구성을 다듬는다.

## 2. 실습 파일 (`../guestbook/`)
| 파일 | 설명 |
|---|---|
| `compose.yaml` | `nginx`(8080 공개) → `web`(방명록 앱) → `redis`(DB) 3개 서비스 구성 |
| `nginx.conf` | `web:5000`으로 요청을 넘기는 리버스 프록시 (서비스 이름으로 접속) |
| `.env.example` | 필요한 환경 변수 예시(`REDIS_PASSWORD`). 실제 `.env`는 Git에 올리지 않음 |

```bash
cp .env.example .env        # 비밀번호 값 설정
docker compose up -d
docker compose ps           # healthy 확인
docker compose up -d --scale web=3
docker compose down        # 컨테이너 삭제 (볼륨 유지)
docker compose down -v     # 볼륨까지 삭제
```

## 3. 핵심 정리
- 메모리 저장 방식은 재시작하면 데이터가 사라지므로 **Redis(DB)** 컨테이너를 따로 두고 앱과 연결한다.
- 같은 Compose 네트워크 안에서는 `REDIS_HOST=redis`처럼 **서비스 이름이 곧 주소**이다.
- **볼륨**(`redis-data`)에 저장하면 컨테이너를 지우고 다시 만들어도 데이터가 유지된다. 단, `down -v`는 볼륨도 지워 데이터가 사라진다.
- `depends_on` + `healthcheck`(`condition: service_healthy`)로 DB가 준비된 뒤에 앱이 시작되게 한다.
- `--scale web=3`으로 웹 컨테이너를 늘리면 화면의 호스트명(컨테이너 ID)이 바뀐다.
- `.env`에는 비밀번호가 들어 있으므로 **Git에 올리지 않고**(`.gitignore`), 대신 값이 비어 있는 `.env.example`을 올린다.

---

## 4. 호기심 문제: web=3을 항상 유지하는 방법

**문제 상황**: `docker compose up -d --scale web=3`으로 web을 3개 띄운 뒤 `docker stop guestbook-web-2`로 하나를 멈추면, 남은 2개가 응답해서 서비스는 살아 있지만 **멈춘 web은 아무도 다시 살리지 않는다.** (`restart: unless-stopped`는 사람이 직접 `stop`한 컨테이너를 다시 켜지 않는다.)

### 해결 방법: "원하는 개수 선언 + 감시 스크립트"

**① 원하는 개수를 `compose.yaml`에 선언** (`guestbook/compose.yaml`)
```yaml
web:
  deploy:
    replicas: 3          # 기본 개수를 3으로 → 명령어에 --scale을 안 붙여도 3개
  restart: unless-stopped   # 프로세스가 죽으면(비정상 종료) 도커가 자동으로 재시작
```

**② 개수를 주기적으로 세서 부족하면 다시 맞추는 스크립트** (`week07/keep-web-3.sh`)

의사코드:
```text
반복 (무한):
    실행 중인 web 개수 = docker compose ps 로 센다
    만약 실행 중인 web 개수 < 3 이면:
        docker compose up -d --scale web=3 --no-recreate   # 부족한 만큼만 다시 띄움
    5초 쉰다
```

실제 코드의 핵심:
```bash
while true; do
    RUNNING=$(docker compose ps --status running -q web | wc -l)
    if [ "$RUNNING" -lt 3 ]; then
        docker compose up -d --scale web=3 --no-recreate
    fi
    sleep 5
done
```

```bash
./week07/keep-web-3.sh &          # 백그라운드로 실행
docker stop guestbook-web-2       # 일부러 하나 멈추기
# 최대 5초 안에 "web 2/3 → 복구 시도"가 출력되고 docker compose ps 에서 다시 3개가 된다
```

이 방법은 수업에서 배운 것만 조합한 것이다.
`--scale`(컴포즈), `restart` 정책(컴포즈), `while`·`if`·`sleep`·`$(...)`·`wc -l`(셸 스크립트), nginx의 `resolver ... valid=5s`(새로 뜬 web의 IP를 5초 안에 다시 찾아 줌).

### 장점
- 새로운 도구 없이 지금까지 배운 것(컴포즈 + 셸 스크립트)만으로 구현할 수 있다.
- 사람이 직접 `stop`해서 멈춘 경우까지 복구한다. (`restart` 정책만으로는 안 됨)
- `--no-recreate`로 정상 동작 중인 컨테이너는 건드리지 않아 서비스에 영향이 적다.
- `docker compose up -d`는 "원하는 상태로 맞추는" 명령이라 여러 번 실행해도 안전하다.

### 단점과 한계
- **즉시 복구가 아니다**: 확인 간격(5초) 동안은 web이 2개뿐이고, 그 사이 nginx가 멈춘 web으로 요청을 보내면 일시적으로 502 오류가 날 수 있다. 간격을 줄이면 도커 명령 호출이 잦아진다.
- **감시자 자체가 단일 장애점**: 스크립트가 죽거나 터미널을 닫으면 아무도 감시하지 않는다. (systemd, cron, 별도 컨테이너로 다시 감시해야 하는 "감시자의 감시자" 문제)
- **컴퓨터 한 대에서만 동작**: 서버(컴퓨터) 자체가 꺼지거나 도커 엔진이 멈추면 스크립트도 같이 죽어서 복구할 수 없다. 다른 서버로 옮기는 것도 불가능하다.
- **직접 만든 로직**: 오류 처리, 반복 실패 시 중단, 로그 관리, 동시에 여러 번 실행되는 경우 등을 모두 직접 챙겨야 한다. 개수만 세므로 "실행 중이지만 응답이 없는" 컨테이너는 놓칠 수 있다.
- 결론: 한 대짜리 실습 환경에서는 충분하지만, 진짜 서비스에서는 **"원하는 개수(replicas)를 선언하면 시스템이 알아서 계속 맞춰 주는"** 쿠버네티스의 Deployment/ReplicaSet이 이 문제의 정식 답이다. (다음 수업 내용)
