# FP32 vs FP8 CNN for FPGA (MNIST)
Train FP32 and FP8 (E4M3) CNNs, export both to QONNX, and from these nodes turn weights, test images and scale factors into VHDL format for FPGA development. The FP8 model was trained using Brevitas quantization-aware training (QAT). Goal of this project is to compare FP32 and FP8 accuracy in hardware.

This repository is also a step-by-step guide: each part of the pipeline has its own chapter in [`docs/`](docs).

Notebook: [FP8_Brevitas_QONNX.ipynb](FP8_Brevitas_QONNX.ipynb)

## Results
| | FP32 | FP8 (E4M3) |
| --- | --- | --- |
| Test accuracy (10,000 images) | 97.47% | 97.45% |
| First 100 test images (in VHDL) | 99 / 100 | 97 / 100 |
| Weight storage (2,324 weights) | 9,296 bytes | 2,324 bytes (4× smaller) |
| Image storage (100 images) | 313,600 bytes | 78,400 bytes (4× smaller) |

## Pipeline
```mermaid
flowchart LR
  A[MNIST] --> B[Train FP32 + FP8<br/>Brevitas QAT]
  B --> C[Export QONNX<br/>.onnx files]
  C --> D[Read weights, scales,<br/>images from graph]
  D --> E[FP8 / FP32<br/>bit patterns]
  E --> F[VHDL code]
```

# How to run
1. Open notebook in Google Colab
2. Restart runtime and run all
3. Final cells downloads .onnx models and VHDL packages
