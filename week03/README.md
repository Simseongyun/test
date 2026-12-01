# Week 03: 셸 스크립팅

## 1. 학습 목표
- 반복 명령어를 셸 스크립트로 작성하고 실행한다.
- 실행 권한, shebang, 경로 처리 방식을 이해한다.
- 환경 변수와 조건문으로 실행 환경을 설정하고 오류에 대응한다.
- Qwen + Ollama 기반 로컬 AI 서비스를 실행하며 자동화의 필요성을 이해한다.

## 2. 실습 파일 (`qwen-web/`)
| 파일 | 설명 |
|---|---|
| `chat.py` | Ollama 서버(`127.0.0.1:11434`)에 질문을 보내고 답변을 웹 페이지로 보여주는 파이썬 웹 프로그램 (`MODEL`, `WEB_PORT`, `APP_NAME` 환경 변수로 설정) |
| `run_py.sh` | shebang(`#!/usr/bin/python3`)과 실행 권한을 확인하는 가장 단순한 예제 |
| `start.sh` | 스크립트 위치로 이동(`cd "$(dirname "$0")"`) 후 `chat.py` 실행 |
| `start_with_export.sh` | `export MODEL="qwen3:0.6b"`로 사용할 모델을 환경 변수로 전달 후 `start.sh` 실행 |
| `start_with_export_2.sh` | `export WEB_PORT="8080"`으로 웹 포트를 바꿔 실행 |

```bash
chmod u+x start.sh      # 실행 권한 부여 (Permission denied 해결)
./start.sh              # http://localhost:8000
./start_with_export_2.sh  # http://localhost:8080
```

## 3. 핵심 정리
- **자동화**: 사람은 오타·순서 실수를 하지만 스크립트는 같은 작업을 매번 똑같이 수행한다.
- **shebang**(`#!/bin/bash`): 스크립트를 어떤 해석기로 실행할지 지정한다.
- **경로**: `cd "$(dirname "$0")"`로 어디서 실행해도 스크립트 위치 기준으로 동작하게 한다.
- **환경 변수**: `export` 한 값은 실행되는 프로그램에 설정으로 전달된다. (`os.environ.get`으로 읽음)
- **종료 상태**: `|| exit 1`처럼 명령의 성공/실패를 판단해 오류 상황을 처리한다.
- **Qwen / Ollama**: Qwen은 답변을 만드는 모델, Ollama는 모델을 실행·관리하는 로컬 서버이다.
