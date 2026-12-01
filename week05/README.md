# Week 05: 도커 기초 + GitHub Issue

## 1. 학습 목표
- 가상머신(하이퍼바이저)과 컨테이너의 차이를 그림으로 설명한다.
- 이미지와 컨테이너의 관계를 설명한다.
- `docker run / ps / logs / exec / stop / rm / images`와 주요 옵션을 사용한다.
- Docker 실습을 **GitHub Issue**로 정의하고 Issue → Branch → PR → Merge로 기록한다.

## 2. 핵심 개념
- "내 컴퓨터에서는 되는데요?" 문제: 앱만 보내면 환경이 달라 실패하므로 **앱 + 실행 환경을 함께 묶어** 보내는 것이 컨테이너다.
- **이미지(붕어빵 틀) → `docker run` → 컨테이너(붕어빵)**
- VM은 OS까지 통째로 가상화하고, 컨테이너는 리눅스 **커널을 공유**하므로 가볍다.
- 컨테이너를 삭제하면 쓰기 계층(writable layer)의 변경 내용도 함께 사라진다.

## 3. 주요 명령어
| 명령어 | 설명 |
|---|---|
| `docker run -d -p 8080:80 --name web nginx` | 백그라운드(`-d`) 실행, 호스트:컨테이너 포트 연결(`-p`) |
| `-e KEY=VALUE` | 환경 변수 전달 |
| `docker ps -a` / `docker images` | 컨테이너 / 이미지 목록 |
| `docker logs`, `docker exec -it <이름> sh` | 로그 확인 / 컨테이너 내부 접속 |
| `docker stop`, `docker rm` | 중지 / 삭제 |

## 4. Issue에서 Merge까지 (GitHub 협업 흐름)
```text
Issue 생성(작업 정의) → Branch 생성 → 작업·기록 → Commit/Push
        → Pull Request(본문에 Close #번호) → Merge → Issue 자동 종료
```
1. `gh issue create`로 "5주차: Docker" 작업 내용과 검증 방법을 Issue에 적는다.
2. `git switch -c` 로 작업 브랜치를 만들고 실습 결과를 README에 기록한다.
3. 커밋·푸시 후 `gh pr create`로 PR을 만들고 본문에 `Close #이슈번호`를 적는다.
4. `gh pr merge --squash --delete-branch`로 병합하면 PR 본문 덕분에 Issue가 자동으로 `CLOSED` 된다.
