#!/bin/bash

# ANSI 색상 코드 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # 색상 없음 (기본값)

echo -e "${BLUE}==================================================${NC}"
echo -e "${BLUE}🚀 Kasm Multi-Architecture Build Test Script${NC}"
echo -e "${BLUE}==================================================${NC}"

# Docker 설치 및 데몬 구동 여부 체크
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ 에러: Docker가 시스템에 설치되어 있지 않거나 PATH에 없습니다.${NC}"
    exit 1
fi

if ! docker info &> /dev/null; then
    echo -e "${RED}❌ 에러: Docker 데몬이 실행 중이 아닙니다. Docker 서비스를 시작해 주세요.${NC}"
    exit 1
fi

# 0단계: compose.yml YAML 스타일 및 문법 검증 (yamllint)
echo -e "${YELLOW}🔍 0단계: compose.yml YAML 스타일 검증 중...${NC}"
if command -v yamllint &> /dev/null; then
    if yamllint compose.yml &> /dev/null; then
        echo -e "👉 YAML 린트 결과: ${GREEN}정상 (PASSED)${NC}"
    else
        echo -e "${RED}⚠️  경고: compose.yml에 YAML 스타일 경고/오류가 감지되었습니다.${NC}"
        yamllint compose.yml
    fi
else
    echo -e "${YELLOW}⚠️  알림: yamllint가 설치되어 있지 않아 스타일 검증을 생략합니다. (설치: apt-get install yamllint)${NC}"
fi
echo -e "${BLUE}--------------------------------------------------${NC}"

# QEMU / Buildx 멀티플랫폼 지원 상태 점검
echo -e "${YELLOW}🔍 1단계: Buildx 멀티플랫폼 가용성 분석 중...${NC}"
SUPPORTED_PLATFORMS=$(docker buildx ls 2>/dev/null | grep -o 'linux/amd64\|linux/arm64' | sort -u | tr '\n' ' ')

if [ -z "$SUPPORTED_PLATFORMS" ]; then
    echo -e "${YELLOW}⚠️  경고: 가용한 Buildx 플랫폼을 감지할 수 없습니다. 기본 네이티브 드라이버를 시도합니다.${NC}"
else
    echo -e "👉 감지된 크로스 빌드 가능 플랫폼: ${GREEN}${SUPPORTED_PLATFORMS}${NC}"
fi

# 빌드 테스트 전용 내부 함수 정의
run_build_test() {
    local platform=$1
    local tag=$2
    
    echo -e "\n${YELLOW}🏗️  [${platform}] 빌드 테스트 구동 중...${NC}"
    local start_time=$(date +%s)
    
    # Buildx 명령어로 해당 플랫폼을 시뮬레이션 빌드 및 로컬 로드
    docker buildx build --platform "$platform" \
        --build-arg BASE_IMAGE=kasmweb/core-ubuntu-noble:1.18.0 \
        -t "$tag" \
        --load .
    
    local exit_code=$?
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    
    if [ $exit_code -eq 0 ]; then
        echo -e "${GREEN}✅ [${platform}] 빌드 완수! (소요 시간: ${duration}초)${NC}"
        return 0
    else
        echo -e "${RED}❌ [${platform}] 빌드 실패! (에러 코드: ${exit_code}, 소요 시간: ${duration}초)${NC}"
        return 1
    fi
}

# 결과 리포트용 변수 초기화
AMD_SUCCESS=false
ARM_SUCCESS=false

# --- 실시간 아키텍처 빌드 수행 ---

# 1. AMD64 빌드 테스트
run_build_test "linux/amd64" "local/kasm:test-amd64"
if [ $? -eq 0 ]; then
    AMD_SUCCESS=true
fi

# 2. ARM64 빌드 테스트
run_build_test "linux/arm64" "local/kasm:test-arm64"
if [ $? -eq 0 ]; then
    ARM_SUCCESS=true
fi

# --- 최종 요약 통계 출력 ---
echo -e "\n${BLUE}==================================================${NC}"
echo -e "${BLUE}📊 최종 빌드 테스트 결과 요약${NC}"
echo -e "${BLUE}==================================================${NC}"

if [ "$AMD_SUCCESS" = true ]; then
    echo -e "  🟢 AMD64 (linux/amd64) : ${GREEN}성공 (SUCCESS)${NC}"
else
    echo -e "  🔴 AMD64 (linux/amd64) : ${RED}실패 (FAILED)${NC}"
fi

if [ "$ARM_SUCCESS" = true ]; then
    echo -e "  🟢 ARM64 (linux/arm64) : ${GREEN}성공 (SUCCESS)${NC}"
else
    echo -e "  🔴 ARM64 (linux/arm64) : ${RED}실패 (FAILED)${NC}"
    echo -e "\n${YELLOW}💡 [도움말]${NC}"
    echo -e "ARM64 빌드가 'exec format error'나 '/bin/sh' 실행 에러로 실패한다면,"
    echo -e "호스트에 QEMU 가상화 도구가 설치되지 않은 상태입니다."
    echo -e "프로젝트 루트의 ${BLUE}README.md -> Troubleshooting${NC} 섹션을 읽고 QEMU를 활성화해 주세요."
fi
echo -e "${BLUE}==================================================${NC}"

# 자동 정리 옵션 (비대화형 대응을 위해 아규먼트에 --cleanup이 붙어있으면 자동 정리)
if [ "$1" = "--cleanup" ]; then
    echo -e "\n${YELLOW}🧹 --cleanup 옵션 감지: 생성된 테스트 이미지 청소 중...${NC}"
    [ "$AMD_SUCCESS" = true ] && docker image rm local/kasm:test-amd64 --force &>/dev/null
    [ "$ARM_SUCCESS" = true ] && docker image rm local/kasm:test-arm64 --force &>/dev/null
    echo -e "${GREEN}정리가 무인 완료되었습니다.${NC}"
else
    # 수동 처리 선택
    echo -e "\n${YELLOW}🧹 테스트용으로 빌드된 임시 이미지를 삭제하시겠습니까? (y/n)${NC}"
    read -r -p "선택: " CLEANUP
    if [[ "$CLEANUP" =~ ^[Yy]$ ]]; then
        echo "임시 빌드 이미지 정리 중..."
        [ "$AMD_SUCCESS" = true ] && docker image rm local/kasm:test-amd64 --force &>/dev/null
        [ "$ARM_SUCCESS" = true ] && docker image rm local/kasm:test-arm64 --force &>/dev/null
        echo -e "${GREEN}정리가 정상 완료되었습니다.${NC}"
    else
        echo -e "${BLUE}생성된 이미지는 'local/kasm:test-amd64' 및 'local/kasm:test-arm64' 태그로 유지됩니다.${NC}"
    fi
fi
