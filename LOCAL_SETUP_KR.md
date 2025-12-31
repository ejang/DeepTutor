# DeepTutor 로컬 실행 가이드

이 가이드는 DeepTutor를 로컬 환경에서 실행하는 방법을 안내합니다.

## 📋 사전 요구사항

- Python 3.10 이상
- Node.js 18 이상 및 npm
- Git

## 🚀 빠른 시작

### 1단계: 저장소 클론 및 환경 설정

```bash
# 저장소 클론 (이미 클론한 경우 건너뛰기)
git clone https://github.com/HKUDS/DeepTutor.git
cd DeepTutor

# 가상 환경 생성 (옵션 A 또는 B 중 선택)

# 옵션 A: conda 사용 (권장)
conda create -n aitutor python=3.10
conda activate aitutor

# 옵션 B: venv 사용
python -m venv venv
# Windows:
venv\Scripts\activate
# macOS/Linux:
source venv/bin/activate
```

### 2단계: 의존성 설치

```bash
# 자동 설치 스크립트 실행 (권장)
bash scripts/install_all.sh

# 또는 수동 설치
pip install -r requirements.txt
npm install
```

### 3단계: 환경 변수 설정

`.env` 파일이 이미 생성되어 있습니다. API 키를 설정해야 합니다.

#### 옵션 1: OpenAI API 사용 (기본)

`.env` 파일을 열어 다음 값들을 설정하세요:

```bash
# OpenAI API 키 입력
LLM_BINDING_API_KEY=your-openai-api-key-here
EMBEDDING_BINDING_API_KEY=your-openai-api-key-here
```

#### 옵션 2: Ollama를 사용한 완전 로컬 실행

Ollama를 사용하면 API 키 없이 완전히 로컬에서 실행할 수 있습니다.

1. **Ollama 설치**

```bash
# macOS
brew install ollama

# Linux
curl -fsSL https://ollama.ai/install.sh | sh

# Windows
# https://ollama.ai/download 에서 다운로드
```

2. **Ollama 모델 다운로드**

```bash
# LLM 모델 다운로드 (예: qwen2.5 또는 llama3)
ollama pull qwen2.5:14b

# Embedding 모델 다운로드
ollama pull nomic-embed-text
```

3. **Ollama 서버 시작**

```bash
ollama serve
```

4. **.env 파일 수정**

`.env` 파일을 다음과 같이 수정하세요:

```bash
# LLM 설정
LLM_BINDING=ollama
LLM_MODEL=qwen2.5:14b
LLM_BINDING_HOST=http://localhost:11434/v1
LLM_BINDING_API_KEY=ollama

# Embedding 설정
EMBEDDING_BINDING=ollama
EMBEDDING_MODEL=nomic-embed-text
EMBEDDING_DIM=768
EMBEDDING_BINDING_HOST=http://localhost:11434/v1
EMBEDDING_BINDING_API_KEY=ollama
```

#### 옵션 3: 다른 OpenAI 호환 API 사용

DeepSeek, Qwen, Gemini 등 OpenAI 호환 API를 제공하는 서비스를 사용할 수 있습니다.

**DeepSeek 예시:**

```bash
LLM_BINDING=openai
LLM_MODEL=deepseek-chat
LLM_BINDING_HOST=https://api.deepseek.com
LLM_BINDING_API_KEY=your-deepseek-api-key

EMBEDDING_BINDING=openai
EMBEDDING_MODEL=deepseek-embedding
EMBEDDING_DIM=1536
EMBEDDING_BINDING_HOST=https://api.deepseek.com
EMBEDDING_BINDING_API_KEY=your-deepseek-api-key
```

**Qwen 예시:**

```bash
LLM_BINDING=openai
LLM_MODEL=qwen-plus
LLM_BINDING_HOST=https://dashscope.aliyuncs.com/compatible-mode/v1
LLM_BINDING_API_KEY=your-qwen-api-key

EMBEDDING_BINDING=openai
EMBEDDING_MODEL=text-embedding-v3
EMBEDDING_DIM=1024
EMBEDDING_BINDING_HOST=https://dashscope.aliyuncs.com/compatible-mode/v1
EMBEDDING_BINDING_API_KEY=your-qwen-api-key
```

### 4단계: 포트 설정 (선택사항)

기본 포트:
- 백엔드 (FastAPI): 8001
- 프론트엔드 (Next.js): 3782

포트를 변경하려면 `config/main.yaml` 파일을 수정하세요:

```yaml
server:
  backend_port: 8001
  frontend_port: 3782
```

### 5단계: 애플리케이션 실행

```bash
# 가상 환경 활성화 (아직 활성화하지 않은 경우)
conda activate aitutor  # 또는: source venv/bin/activate

# 웹 인터페이스 시작 (프론트엔드 + 백엔드)
python scripts/start_web.py

# 또는 CLI 인터페이스만 실행
python scripts/start.py
```

### 6단계: 접속

브라우저에서 다음 주소로 접속하세요:

- **프론트엔드**: http://localhost:3782
- **API 문서**: http://localhost:8001/docs
- **헬스 체크**: http://localhost:8001/api/v1/knowledge/health

## 📚 지식 베이스 생성

1. http://localhost:3782/knowledge 접속
2. "New Knowledge Base" 클릭
3. 지식 베이스 이름 입력
4. PDF, TXT, MD 파일 업로드
5. 백그라운드에서 처리 완료 대기

## 🎯 데모 데이터 사용 (선택사항)

빠르게 시스템을 체험하려면 데모 데이터를 다운로드하세요:

1. [Google Drive](https://drive.google.com/drive/folders/1iWwfZXiTuQKQqUYb5fGDZjLCeTUP6DA6?usp=sharing)에서 데모 패키지 다운로드
2. `data/` 디렉토리에 압축 해제
3. 시스템 시작 시 자동으로 인식됨

> **참고**: 데모 지식 베이스는 `text-embedding-3-large` (dimension=3072)를 사용합니다.

## ❓ 문제 해결

### 백엔드 시작 실패

```bash
# Python 버전 확인
python --version  # 3.10 이상이어야 함

# 의존성 재설치
pip install -r requirements.txt
```

### 포트 사용 중 오류

```bash
# macOS/Linux: 프로세스 찾기 및 종료
lsof -i :8001
kill -9 <PID>

# Windows: 프로세스 찾기 및 종료
netstat -ano | findstr :8001
taskkill /PID <PID> /F
```

### npm 명령을 찾을 수 없음

```bash
# Conda 사용 (권장)
conda install -c conda-forge nodejs

# 또는 공식 웹사이트에서 다운로드
# https://nodejs.org/
```

### 프론트엔드가 백엔드에 연결할 수 없음

`web/.env.local` 파일을 생성하고 다음 내용을 추가하세요:

```bash
NEXT_PUBLIC_API_BASE=http://localhost:8001
```

## 🔧 고급 설정

### LLM 파라미터 조정

`config/agents.yaml` 파일에서 각 모듈의 temperature와 max_tokens를 조정할 수 있습니다.

### 로깅 설정

`config/main.yaml` 파일에서 로깅 레벨을 조정할 수 있습니다:

```yaml
logging:
  level: DEBUG  # DEBUG, INFO, WARNING, ERROR
  save_to_file: true
  console_output: true
```

## 💡 유용한 팁

1. **API 비용 절감**: Ollama를 사용하면 API 비용 없이 완전 로컬에서 실행 가능
2. **성능 최적화**: 더 작은 모델 사용 (예: qwen2.5:7b, llama3:8b)
3. **개발 모드**: 백엔드와 프론트엔드를 별도 터미널에서 실행하여 디버깅 용이

```bash
# 터미널 1: 백엔드만 실행
cd /home/user/DeepTutor
python -m uvicorn src.api.main:app --reload --port 8001

# 터미널 2: 프론트엔드만 실행
cd /home/user/DeepTutor/web
npm run dev
```

## 📞 도움말

- 문제가 발생하면 [GitHub Issues](https://github.com/HKUDS/DeepTutor/issues)에 보고해주세요
- 자세한 문서는 [공식 웹사이트](https://hkuds.github.io/DeepTutor/)를 참고하세요
