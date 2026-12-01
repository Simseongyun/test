# ---------------------------------------------------------------
# 방명록 앱 이미지를 만드는 레시피 (각 줄 설명)
# ---------------------------------------------------------------

# 베이스 이미지: 파이썬 3.12가 설치된 가벼운(slim) 리눅스에서 시작
FROM python:3.12-slim

# 컨테이너 안의 작업 폴더를 /app으로 지정 (없으면 자동 생성)
WORKDIR /app

# 의존성 목록만 먼저 복사 → requirements.txt가 안 바뀌면 아래 pip 설치 레이어를 캐시로 재사용
COPY requirements.txt .
# 이미지를 만드는 동안 라이브러리 설치 (--no-cache-dir: 캐시를 남기지 않아 용량 절약)
RUN pip install --no-cache-dir -r requirements.txt

# 나머지 소스 코드를 복사 (자주 바뀌므로 뒤에 둠)
COPY . .

# root가 아닌 일반 사용자 appuser를 만들고, 이후 명령은 그 사용자로 실행 (보안)
RUN useradd -m appuser
USER appuser

# 환경 변수 기본값 설정 (docker run -e 로 덮어쓸 수 있음)
ENV APP_TITLE="심성윤의 방명록" \
    THEME_COLOR="#0054A6"

# 이 앱이 5000번 포트를 사용한다고 알리는 선언 (실제 연결은 docker run -p 로 함)
EXPOSE 5000

# 컨테이너가 시작될 때 실행할 명령
CMD ["python", "app.py"]
