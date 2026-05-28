# 🖥️ Kasm Custom Developer Workspace

[![Docker](https://img.shields.io/badge/Docker-24.08+-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![Ubuntu Noble](https://img.shields.io/badge/OS-Ubuntu%2024.04%20LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)](https://ubuntu.com/)
[![Architecture](https://img.shields.io/badge/Arch-AMD64%20%2F%20ARM64-blueviolet?style=for-the-badge)](https://github.com/)

**Kasm Custom Developer Workspace**는 웹 브라우저를 통해 언제 어디서나 VNC 기반 가상 데스크톱에 접속하여 개발 및 미디어 작업을 수행할 수 있는 Ubuntu Noble(24.04 LTS) 기반 커스텀 가상 머신 환경입니다. 

기존 Kasm 코어 이미지 위에 **다양한 브라우저, 자막 및 미디어 도구, 에디터**를 탑재하였으며, **AMD64 및 ARM64(Apple Silicon 등) 아키텍처를 모두 동적으로 지원**하도록 고안되었습니다.

---

## ✨ 주요 특징 (Key Features)

* **다중 브라우저 환경**: `Firefox` 및 개인정보 보호에 유용한 `Brave` 브라우저가 공통 기본 제공되며, `AMD64` 기종에서는 `Google Chrome`이 추가 연동되어 풍부한 브라우징 옵션을 즐기실 수 있습니다.
* **통합 개발 에디터**: Microsoft 공식 리포지토리를 통한 아키텍처 맞춤형 `VS Code(code)`가 사전 완비되어 즉시 개발을 진행할 수 있습니다.
* **강력한 미디어 및 자막 작업 도구**: 
  * `vlc` (미디어 재생기)
  * `ffmpeg` (명령행 미디어 스트리밍 및 트랜스코딩 유틸리티)
  * `mkvmerge` (`mkvtoolnix` 패키지 탑재로 자막 및 영상 결합 기능 지원)
  * `libsubtitles-perl` (자막 처리를 위한 펄 확장 모듈)
  * `iconv` (유니코드 변환 및 텍스트 인코딩 정규화 기본 탑재)
* **DooD (Docker-out-of-Docker) 지원**: 컨테이너 내부에서 호스트 데몬의 Docker CLI 및 `compose-plugin`을 활용하여 새로운 컨테이너를 가동할 수 있습니다.
* **한국어 로케일 탑재**: `ko_KR.UTF-8` 환경변수가 세팅되어 한국어 환경 구성이 원활합니다.

---

## 🛠️ 프로젝트 구조 (Project Structure)

```text
kasm-workspace/
├── Dockerfile       # 가상 데스크톱 커스텀 패키지 빌드 정의서
├── compose.yml      # 포트, 볼륨 마운트, 헬스 체크 등 서비스 오케스트레이션 정의서
└── README.md        # 프로젝트 설명서 (본 파일)
```

---

## 🚀 빠른 시작 (Quick Start)

### 1. 사전 요구사항 (Prerequisites)
시스템에 `Docker`와 `Docker Compose`가 사전에 설치되어 있어야 합니다.

### 2. 가상 데스크톱 빌드 및 실행
프로젝트 루트 폴더에서 아래 명령어를 실행하여 컨테이너 환경을 구축하고 백그라운드로 구동합니다.

```bash
# 1. 이미지를 처음부터 깨끗하게 빌드합니다. (Multi-Arch 자동 처리)
docker compose build --no-cache

# 2. 컨테이너를 백그라운드에서 백그라운드로 기동합니다.
docker compose up -d
```

### 3. 웹 데스크톱 접속 및 계정 정보
컨테이너 가동 완료 후, 웹 브라우저를 통해 가상 데스크톱에 직접 안전하게 액세스할 수 있습니다.

* **접속 주소**: `https://localhost:6901`
* **사용자 계정**: `kasm_user`
* **접속 패스워드**: `kasm2026`

> [!WARNING]
> Kasm 데스크톱은 자체 발급(Self-signed) SSL 인증서를 기본 사용하므로 웹 브라우저 접속 시 "안전하지 않음" 경고가 발생할 수 있습니다. **고급 설정** 또는 **위험을 감수하고 계속 진행**을 선택해 주시면 안전하게 로그인 화면으로 넘어갑니다.

---

## 🔌 호스트와 볼륨 공유 (Volume Mounts)
본 프로젝트는 기본 설정으로 호스트의 `/media` 경로를 컨테이너의 `/media`로 다이렉트 바인딩하고 있습니다.

```yaml
volumes:
  media_volume:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /media  # 호스트의 로컬 저장소 연결 경로
```
호스트 PC에서 대용량 미디어나 외장 하드 등을 `/media` 경로에 마운트해 두면, 가상 데스크톱 브라우저 및 VLC 등의 플레이어에서 곧바로 읽고 쓸 수 있어 대용량 미디어 처리에 매우 유용합니다.

---

## 🐳 아키텍처 빌드 호환성 (Multi-Architecture)
`Dockerfile`은 아키텍처별 하드코딩이 아닌 동적 매핑 기술(`$(dpkg --print-architecture)`)을 통해 설계되었습니다. 본인의 호스트 아키텍처에 맞춰 빌드하거나, Buildx 크로스 컴파일러를 통해 가상 아키텍처 빌드 테스트가 가능합니다.

### 💻 1. 호스트 아키텍처 기본 빌드 (네이티브 빌드)
사용 중이신 PC 또는 서버의 기본 아키텍처 환경에 맞춰 즉시 빌드합니다.
```bash
docker compose build --no-cache
```

### 🌐 2. Docker Buildx를 이용한 아키텍처 타겟 빌드 (크로스 빌드)
Docker Desktop의 Buildx 기능을 이용해 다른 아키텍처용 이미지를 로컬에서 시뮬레이션 및 교차 빌드할 수 있습니다.

#### A. ARM64 환경 빌드 시뮬레이션 (Apple Silicon, ARM 서버용)
```bash
docker buildx build --platform linux/arm64 --build-arg BASE_IMAGE=kasmweb/core-ubuntu-noble:1.18.0 -t local/kasm:1.18.0-arm64 --load .
```
> [!NOTE]
> ARM64용 Google Chrome 공식 패키지 저장소는 순차 동기화 중이므로, ARM64 빌드 시에는 빌드 깨짐 방지를 위해 크롬 설치 단계를 안전하게 자동 스킵하고 이미 설치 완료된 Firefox 및 Brave 브라우저를 통해 완벽한 웹 기능을 지원합니다.

#### B. AMD64 환경 빌드 시뮬레이션 (인텔/AMD PC 및 일반 클라우드 서버용)
```bash
docker buildx build --platform linux/amd64 --build-arg BASE_IMAGE=kasmweb/core-ubuntu-noble:1.18.0 -t local/kasm:1.18.0-amd64 --load .
```

---

### ⚙️ 제공 기능 상태 (아키텍처 개별)
* **브라우저 지원**: AMD64 기종에서는 `Google Chrome`, `Firefox`, `Brave` 3종이 모두 탑재되며, ARM64 기종에서는 APT 패키지 무결성을 위해 `Firefox`와 `Brave` 2종의 강력한 브라우징 환경이 안정적으로 설치됩니다.
* **통합 에디터**: 아키텍처 매핑을 거쳐 ARM64에는 ARM64 버전의 `VS Code`, AMD64에는 AMD64 버전의 `VS Code`가 지능적으로 맞춤 완비됩니다.

---

## 🧪 멀티 아키텍처 자동화 테스트 (test.sh)
프로젝트에 포함된 통합 쉘 스크립트인 `test.sh`를 활용해, 단일 호스트 머신에서 AMD64 및 ARM64 가상 빌드 결과와 속도를 원클릭으로 일괄 자동화 검증할 수 있습니다.

### 💡 주요 기능
* **크로스 빌드 엔진 감지**: 도커 빌더 엔진의 가상 아키텍처 드라이버 및 호스트 매핑 여부를 진단합니다.
* **실시간 시간 측정**: 각 빌드 수행 시 소요된 빌드 완료 시간(초)을 측정 및 기록합니다.
* **임시 빌드 이미지 정비**: 테스트 목적으로 만들어진 대용량 임시 이미지 청소를 무인 또는 대화형으로 관리합니다.

### 🚀 사용법
```bash
# A. 일반형 테스트 모드 (이미지 정비 여부를 빌드 완료 후 대화형 y/n으로 수행)
./test.sh

# B. 무인 자동 청소 테스트 모드 (빌드 검증 후 테스트용 임시 이미지를 완전 자동 삭제, CI용)
./test.sh --cleanup
```

---

## ❓ 자주 묻는 질문 및 문제 해결 (Troubleshooting)

### 🚨 `exec /bin/sh: exec format error` 에러가 발생합니다

이 오류는 컨테이너 베이스 이미지의 CPU 아키텍처와 빌드를 수행하고 있는 호스트의 CPU 아키텍처가 충돌하거나, 가상 에뮬레이터 구성이 올바르지 않을 때 발생하는 **CPU 아키텍처 불일치(Architecture Mismatch)** 오류입니다.

#### 💡 해결 방법 A. 단순 로컬 이미지 캐시 꼬임 정리
호스트 컴퓨터 아키텍처와 다른 아키텍처용 이미지 캐시가 로컬에 강제 저장되어 있는 경우입니다. 캐시를 비우고 완전히 깨끗한 상태에서 다시 빌드합니다.

```bash
# 1. 빌드 캐시 및 기존 베이스 이미지 완전 삭제
docker builder prune -a -f
docker image rm kasmweb/core-ubuntu-noble:1.18.0 local/kasm:latest --force

# 2. 호스트 아키텍처에 맞춰 빌드 캐시 없이 재빌드
docker compose build --no-cache
```

#### 💡 해결 방법 B. 크로스 빌드(ARM64 타겟 등)를 위한 QEMU 에뮬레이터 부재
AMD64(x86_64) PC에서 ARM64 이미지를 크로스 빌드할 때, 가상 해석 엔진이 부재하여 발생하는 현상입니다. 호스트 시스템에 QEMU 가상화 도구를 수동 활성화해야 합니다. (Ubuntu / Debian 기준)

```bash
# 1. 호스트에 QEMU 에뮬레이터 설치
sudo apt-get update && sudo apt-get install -y qemu-user-static binfmt-support

# 2. Docker 빌드 엔진에 가상 아키텍처 활성화 핸들러 등록
docker run --rm --privileged multiarch/qemu-user-static --reset -p yes
```
