ARG BASE_IMAGE=kasmweb/core-ubuntu-noble:1.18.0
FROM ${BASE_IMAGE}
USER root

# 1. 패키지 업데이트 및 기본 도구 (Docker 설치를 위한 lsb-release 추가)
RUN apt-get update && apt-get install -y sudo curl wget gpg gnupg2 lsb-release ca-certificates

# 2. Chrome, Firefox & Brave 설치
RUN apt-get install -y firefox

# Chrome 설치 (Google 공식 APT 리포지토리를 통한 설치 - amd64 대상)
# (참고: 구글 크롬 ARM64 리눅스 패키지는 순차 배포 중으로, 공식 저장소 동기화 지연에 따른 빌드 깨짐을 방지하기 위해 amd64에서만 설치를 활성화합니다)
RUN if [ "$(dpkg --print-architecture)" = "amd64" ]; then \
        wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor -o /etc/apt/keyrings/google-chrome.gpg \
        && echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/google-chrome.gpg] http://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list \
        && apt-get update && apt-get install -y google-chrome-stable; \
    else \
        echo "Google Chrome Stable is currently in gradual rollout for arm64. Skipping to ensure build success (Firefox & Brave are available)."; \
    fi

# Brave 브라우저 설치 (arch 파라미터를 dpkg로 명시하여 ARM64/AMD64 호환)
RUN curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg] https://brave-browser-apt-release.s3.brave.com/ stable main" > /etc/apt/sources.list.d/brave-browser-release.list \
    && apt-get update && apt-get install -y brave-browser

# 3. VS Code 설치 (Keyserver 활용 방식 - 아키텍처 자동 매핑)
RUN mkdir -p /etc/apt/keyrings \
    && curl -fSsL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor -o /etc/apt/keyrings/packages.microsoft.gpg \
    && chmod 644 /etc/apt/keyrings/packages.microsoft.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" > /etc/apt/sources.list.d/vscode.list \
    && apt-get update && apt-get install -y code

# 4. DBeaver 설치
# RUN add-apt-repository ppa:serge-rider/dbeaver-ce -y \
#     && apt-get update && apt-get install -y dbeaver-ce

# 4-2. 미디어 및 자막 편집 도구 설치 (vlc, mkvmerge, ffmpeg, iconv, libsubtitles-perl)
# (참고: mkvmerge는 mkvtoolnix 패키지에 포함되어 있으며, iconv는 시스템 기본 탑재 유틸리티입니다)
RUN apt-get update && apt-get install -y \
    vlc \
    ffmpeg \
    mkvtoolnix \
    libsubtitles-perl \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# 5. Docker CLI 설치 (DooD용)
RUN install -m 0755 -d /etc/apt/keyrings \
    && curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg \
    && chmod a+r /etc/apt/keyrings/docker.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" > /etc/apt/sources.list.d/docker.list \
    && apt-get update && apt-get install -y docker-ce-cli docker-compose-plugin

# 6. 사용자 권한 설정 (kasm-user에게 sudo 부여 및 docker 그룹 설정)
# 보통 호스트의 docker GID는 999 또는 998입니다.
RUN if getent group 999; then \
        GROUP_NAME=$(getent group 999 | cut -d: -f1); \
    else \
        GROUP_NAME="docker_host"; \
        groupadd -g 999 $GROUP_NAME; \
    fi \
    && usermod -aG $GROUP_NAME kasm-user \
    && echo "kasm-user ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers

USER kasm-user
