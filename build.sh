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

docker rmi ${ORG}/${IMAGE_NAME}:${TAG} || true
docker build -t ${ORG}/${IMAGE_NAME}:${TAG} .

docker run -it --rm -v $(pwd)/u-boot:/src -w /src ${ORG}/${IMAGE_NAME}:${TAG} ./build.sh
