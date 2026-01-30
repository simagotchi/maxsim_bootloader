#!/bin/bash
set -u
set -e

if [[ ${UID} -ne 0 ]]; then
  echo "Run the script from root account"
  exit 0
fi

ORG=simagotchi
IMAGE_NAME=bootloader-builder
TAG=latest

BUILD_DOCKER=n
BUILD_BOOTLOADER=n
RUN_MENUCONFIG=n
CLEAN_BOOTLOADER=n

if [[ $# -eq 0 ]]; then
  echo "$0 docker|build|menuconfig|clean"
fi

function rebuild_docker()
{
  docker rmi ${ORG}/${IMAGE_NAME}:${TAG} || true
  docker build -t ${ORG}/${IMAGE_NAME}:${TAG} .
}

function run_menuconfig()
{
  docker run -it --rm -v $(pwd)/u-boot:/src -w /src ${ORG}/${IMAGE_NAME}:${TAG} ./menuconfig.sh
}

function run_build()
{
  [[ -e "output" ]] && rm -r output
  mkdir -p output
  docker run --rm -v $(pwd)/output:/out -v $(pwd)/u-boot:/src -w /src ${ORG}/${IMAGE_NAME}:${TAG} ./build.sh
}

function run_clean()
{
  docker run -it --rm -v $(pwd)/u-boot:/src -w /src ${ORG}/${IMAGE_NAME}:${TAG} make clean
}

function process_args()
{
  while [ $# -gt 0 ]; do
    echo $1
    case $1 in
      docker)
        BUILD_DOCKER=y
        shift 1
      ;;
      clean)
        CLEAN_BOOTLOADER=y
        shift 1
        ;;
      build)
        BUILD_BOOTLOADER=y
        shift 1
      ;;
      menuconfig)
        RUN_MENUCONFIG=y
        shift 1
      ;;
    esac
  done
}

process_args $*
[[ "${BUILD_DOCKER}" = "y" ]] && rebuild_docker
[[ "${CLEAN_BOOTLOADER}" = "y" ]] && run_clean
[[ "${RUN_MENUCONFIG}" = "y" ]] && run_menuconfig
[[ "${BUILD_BOOTLOADER}" = "y" ]] && run_build


