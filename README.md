# FP32 vs FP8 CNN for FPGA (MNIST)
Train FP32 and FP8 (E4M3) CNNs, export to QONNX, and from these nodes turn weights, test images and scale factors into VHDL format. The FP8 model was trained using Brevitas quantization-aware training (QAT). Goal of this project is to be able to compare FP32 and FP8 accuracy in hardware.

Notebook: [FP8_Brevitas_QONNX.ipynb](FP8_Brevitas_QONNX.ipynb)

# How to run
1. Open notebook in Google Colab
2. Restart runtime and run all
3. Final cell downloads VHDL packages
