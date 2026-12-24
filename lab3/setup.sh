#!/bin/bash
set -euxo pipefail
python -V
python -c 'import torch;print(torch.__version__,torch.version.hip, torch.cuda.get_device_name(0));print(torch.ones(2,device="cuda")*3)'
python -m pip install -i https://pypi.tuna.tsinghua.edu.cn/simple --timeout 25 --retries 2 --only-binary=:all: 'numpy<2' 'opencv-python==4.10.0.84' ultralytics==8.4.254 shapely lap scipy matplotlib pyyaml polars
cp /course/yolo26[ns].pt .
python -c 'import ultralytics,torch,cv2;print(ultralytics.__version__,torch.__version__,cv2.__version__)'
