# Week 06: 도커파일

## 1. 학습 목표
- Dockerfile 주요 명령어(`FROM, WORKDIR, COPY, RUN, EXPOSE, CMD, ENV`)를 설명한다.
- 레이어 캐시의 원리와 명령어 순서의 중요성을 이해한다.
- 제공된 앱을 Dockerfile로 이미지화해 실행하고, 이미지를 레지스트리(ghcr.io)로 공유한다.
- 멀티 아키텍처 빌드(`buildx`)의 필요성을 이해한다.

## 2. 실습 파일 (`../guestbook/`)
| 파일 | 설명 |
|---|---|
| `Dockerfile` | `python:3.12-slim` 기반 방명록 이미지. 의존성(`requirements.txt`)을 먼저 설치하고 소스를 나중에 복사해 캐시 활용 |
| `Dockerfile.multistage` | builder 단계에서만 빌드 도구를 쓰고 결과물만 최종 이미지에 담는 멀티스테이지 빌드 |
| `.dockerignore` | `.git`, `__pycache__` 등을 빌드 컨텍스트에서 제외 |

```bash
docker build -t guestbook:v1 .
docker run -d -p 8080:5000 --name guestbook guestbook:v1
docker build -f Dockerfile.multistage -t guestbook:slim .   # 용량 비교
docker images | grep guestbook
```

## 3. 핵심 정리
- Dockerfile은 이미지를 만드는 방법을 코드로 적은 **레시피**이다. (`FROM → WORKDIR → COPY → RUN → ENV → EXPOSE → CMD`)
- `RUN`은 이미지를 **만들 때**, `CMD`는 컨테이너를 **켤 때** 실행된다. `EXPOSE`는 사용할 포트를 알리는 선언일 뿐이다.
- 설정 우선순위: 코드 기본값 < `ENV` < `docker run -e`
- **레이어 캐시**: 자주 바뀌는 것(소스 코드)은 뒤에 두어야 빌드가 빠르다.
- 배포 흐름: `build → tag → push(ghcr.io) → (친구) pull → run`
- Apple Silicon처럼 CPU 구조가 다른 환경을 위해 `docker buildx build --platform linux/amd64,linux/arm64`로 멀티 아키텍처 빌드를 한다.
- 컨테이너를 재시작하면 방명록 글이 사라진다 → 메모리에 저장하기 때문이며, 다음 시간(Compose의 볼륨/DB)에서 해결한다.
