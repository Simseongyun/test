# 10주차 과제: Deployment와 Service

## 1. Replicas 5개 스케일링 결과 (`kubectl get pods`)
Deployment의 replicas 수를 5로 변경한 후 실행 결과

```bash
$ kubectl scale deployment guestbook --replicas=5
$ kubectl get pods
NAME                        READY   STATUS    RESTARTS   AGE
guestbook-d579db6c5-2x8lp   1/1     Running   0          10s
guestbook-d579db6c5-5l8pt   1/1     Running   0          5m
guestbook-d579db6c5-9q2mr   1/1     Running   0          10s
guestbook-d579db6c5-k4z7t   1/1     Running   0          10s
guestbook-d579db6c5-rdzbn   1/1     Running   0          5m
```

## 2. 서비스를 통과한 요청의 Pod hostname
- Service(`guestbook`)는 selector(`app=guestbook`)가 같은 Pod들에 요청을 나눠 준다.
- 브라우저를 새로고침하거나 아래 명령을 반복하면 화면의 `Pod/Host` 값이 Pod마다 바뀌는 것을 볼 수 있다.
```bash
for i in 1 2 3 4 5 6; do curl -s localhost:8080 | grep -o "guestbook-[a-z0-9-]*" | head -1; done
```

## 3. Pod 강제 삭제 → 자동 복구
```bash
kubectl delete pod <pod-이름>     # Pod 하나 삭제
kubectl get pods -w              # 새 Pod가 Pending → Running 으로 생성되는 것 확인
```
- Deployment(ReplicaSet)가 "원하는 상태(replicas 5)"와 "현재 상태(4개)"의 차이를 발견하고 새 Pod를 만들어 5개로 되돌린다. (선언형)

## 4. 롤링 업데이트와 롤백 (v1 → v2)
```bash
kubectl set image deployment/guestbook web=<이미지>:v2   # 이미지 변경 → 롤링 업데이트
kubectl rollout status deployment/guestbook             # 진행 상황
kubectl rollout history deployment/guestbook            # 리비전(REVISION) 목록
kubectl rollout undo deployment/guestbook               # 직전 버전으로 롤백
```
- 롤링 업데이트: 새 Pod를 하나씩 띄우고 옛 Pod를 하나씩 내려서 서비스 중단 없이 교체한다.
- 롤백: 문제가 생기면 이전 ReplicaSet으로 되돌린다.
