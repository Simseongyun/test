# 프로젝트: 방명록 DevOps 파이프라인 완주 기록

> 작성자: 심성윤 ([Simseongyun](https://github.com/Simseongyun))
> 6주차부터 이어 온 방명록(Flask + Redis)을 컨테이너화하고, GitHub Actions · GHCR · Kubernetes · Argo CD로 배포하는 파이프라인을 끝까지 완주한 기록입니다.

## 1. 전체 흐름

```text
코드 수정 ─▶ git push ─▶ PR (Branch Protection) ─▶ GitHub Actions (Lint → Test → Build)
        ─▶ ghcr.io/simseongyun/guestbook:<커밋해시> ─▶ deployment.yaml 이미지 태그 변경(PR)
        ─▶ Argo CD가 Git과 동기화(Sync) ─▶ Kubernetes(minikube) 배포 ─▶ 모니터링
```

| 단계 | 도구 | 이 프로젝트에서의 역할 |
|---|---|---|
| 컨테이너 | Docker / Compose | `Dockerfile`로 이미지화, `compose.yaml`로 nginx + web + redis 구성 |
| CI | GitHub Actions | `ruff` 검사 → 단위 테스트 → 이미지 빌드·GHCR 게시 (`.github/workflows/build.yml`) |
| 저장소 보호 | Branch Protection | main 직접 push 차단, PR + `build` 검사 통과해야 머지 |
| 오케스트레이션 | Kubernetes (minikube) | Deployment(replicas 2) + Service(NodePort 30080) + Redis, ConfigMap/Secret, Probe |
| CD / GitOps | Argo CD | Git의 `guestbook/k8s`를 지켜보다 자동 반영 (`prune`, `selfHeal`) |

자세한 아키텍처·실행 방법은 [week13/README.md](../week13/README.md)를 참고하세요.

## 2. 설정 변경 실습 (프로젝트 조건)
따라 치기만 하지 않고 설정을 바꿔서 결과를 확인하는 항목입니다. 실제로 해 본 것만 남기고, 한 것은 결과 화면(캡처)을 함께 붙이세요.

| 바꾼 것 | 위치 | 확인 방법 |
|---|---|---|
| `APP_TITLE`을 본인 이름으로 | `guestbook/k8s/configmap.yaml` (`심성윤의 방명록 (k8s)`) | ConfigMap 수정 → `kubectl rollout restart deployment guestbook` → 화면 제목 확인 |
| `THEME_COLOR` 변경 | `guestbook/k8s/configmap.yaml` | 이미지 재빌드 없이 색이 바뀌는지 확인 |
| `replicas` 수정 | `guestbook/k8s/deployment.yaml` | `kubectl get pods`로 Pod 개수 확인 (Argo CD가 Git 값으로 유지) |
| 포트 변경 | `guestbook/compose.yaml` (`8080:80`), `service.yaml` (`nodePort`) | 접속 주소 변경 확인 |
| Probe 경로를 일부러 틀리게 → 원복 | `deployment.yaml`의 `livenessProbe.path` | `RESTARTS` 증가 확인 후 `/healthz`로 되돌림 |
| 코드 수정 → 이미지 빌드·푸시 | `guestbook/` | Actions 성공 후 GHCR의 새 태그 확인 → `deployment.yaml` 태그 PR |

## 3. 도구별로 알게 된 점
- **Docker / Compose**: "내 컴퓨터에서만 되는" 문제를 이미지로 해결한다. 컴포즈는 앱·DB·프록시를 파일 하나로 정의하지만 컴퓨터 한 대 안에서만 동작한다.
- **Kubernetes**: replicas를 *선언*하면 시스템이 계속 그 상태를 맞춘다(자가 치유, 롤링 업데이트). Secret은 암호화가 아니라 Base64라서 그 자체로는 안전하지 않다.
- **GitHub Actions**: 푸시/PR마다 검사·테스트·빌드를 자동 실행해 깨진 코드가 main에 들어오는 것을 막는다.
- **Argo CD**: Git이 곧 진실(GitOps). 클러스터 안에서 Git을 가져오는 Pull 방식이라 바깥에 클러스터 권한을 줄 필요가 없다.

> 다시 프로젝트를 진행한다면 먼저 할 일: (직접 한두 문장 추가)

## 4. 실패담 (증상 → 확인 → 원인 → 조치 → 결과)

**① Pod가 `CrashLoopBackOff`로 계속 재시작**
- 증상: 파드가 뜨자마자 종료되고 재시작이 반복됨
- 확인: `kubectl get pods`, `kubectl describe pod`, `kubectl logs` (에러 로그 없음)
- 원인: `app.py`에서 서버를 실행하는 `app.run(host="0.0.0.0", port=5000)`이 빠져 프로세스가 바로 끝남
- 조치: 실행 구문 추가 후 이미지 재빌드·재배포
- 결과: `guestbook` Pod `1/1 Running` 유지

**② 화면 제목이 `CI/CD CI/CD`로 두 번 표시**
- 증상: 제목이 중복되어 출력
- 확인: 화면과 `configmap.yaml`, `templates/index.html` 비교
- 원인: ConfigMap의 `APP_TITLE`과 HTML 템플릿 양쪽에 같은 문구가 들어 있었음
- 조치: `APP_TITLE`에서 중복 문구 제거 후 `rollout restart`
- 결과: 제목이 한 번만 정상 출력

**③ Minikube에서 이미지를 받지 못함 (ImagePullBackOff)**
- 증상: Pod가 `ErrImagePull` / `ImagePullBackOff`
- 확인: `kubectl describe pod` 하단 Events
- 원인: `deployment.yaml`의 이미지 주소가 실제 GHCR 주소(`ghcr.io/<아이디>/guestbook`)와 다름. GHCR 패키지가 비공개이면 인증도 필요
- 조치: 이미지 주소를 `ghcr.io/simseongyun/guestbook`으로 수정, 패키지를 Public으로 설정
- 결과: 이미지를 받아 Pod 정상 실행

> 위 실패담은 저장소에 기록된 트러블슈팅(week12, week13)을 정리한 것입니다. 발표 전에 직접 한 번 재현해 보고, 실제로 겪은 내용으로 다듬어 쓰는 것이 좋습니다.

## 5. 제출 / 발표 정보
- 저장소: https://github.com/Simseongyun/test
- 이미지: `ghcr.io/simseongyun/guestbook`
