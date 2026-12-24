#!/bin/bash
set -eu
cd "$(dirname "$0")"
: "${DATA:?Set DATA to the read-only course share}"
docker run -d --name vision_dec24 --shm-size=16g --device=/dev/kfd --device=/dev/mkfd --device=/dev/dri -v /opt/hyhal:/opt/hyhal --group-add video -v "$PWD:/lab" -v "$DATA:/course:ro" -w /lab image.sourcefind.cn:5000/dcu/admin/base/pytorch:2.1.0-centos7.6-dtk23.10-py38 sleep infinity
docker exec vision_dec24 bash setup.sh
