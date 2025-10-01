#!/usr/bin/env bash
set -euo pipefail

IMAGE_NAME=python-jsonserver
TAG=$(uv version | gawk '{print $NF}')
REMOTE_IMG_TAG=docker.io/pbhowmic/${IMAGE_NAME}:$TAG
echo -n ${REMOTE_IMG_TAG}
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
uv export --format requirements.txt > ${SCRIPT_DIR}/requirements.txt
docker build --no-cache "${SCRIPT_DIR}" -t ${IMAGE_NAME}
docker tag ${IMAGE_NAME} ${REMOTE_IMG_TAG}
docker push ${REMOTE_IMG_TAG}
#kind load docker-image  ${IMAGE_NAME} -n deploydocus
