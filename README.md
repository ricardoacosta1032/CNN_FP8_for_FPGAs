# FP32 vs FP8 CNN for FPGA (MNIST)
Train FP32 and FP8 (E4M3) CNNs, export to QONNX, and from these nodes turn weights, test images and scale factors into VHDL format. The FP8 model was trained using Brevitas quantization-aware training (QAT). Goal of this project is to be able to compare FP32 and FP8 accuracy in hardware.

Notebook: [FP8_Brevitas_QONNX.ipynb](FP8_Brevitas_QONNX.ipynb)

# How to run
1. Open notebook in Google Colab
2. Restart runtime and run all
3. Final cell downloads VHDL packages

## Dependencies
Python 3.13

Pytorch 2.14.1

Brevitas 0.13.4

QONNX 1.0.0

ONNX 1.23.2

Onnxscript 0.7.2

Onnxoptimizer 0.4.2

Netron 9.4.0

## Pipeline
Setup Device and Dataset -> Setup FP32 and FP8 Models -> Train FP32 and FP8 Models -> Export Models as QONNX -> QONNX to VHDL

### Dataset 
MNIST (28x28)

### Models
Input = 1x1x28x28, weight = 4x1x3x3

Conv1 = 1x4x13x13, weights = 8x4x3x3

Conv2 = 1x200, weights = 10x200

fc = 1x10

FP8: Every layer has an FP8 weight and input quantizer from Brevitas (FpOCPWeightPerTensorFloat / FpOCPActPerTensorFloat + Fp8e4m3Mixin)
- Format (OCP E4M3): 1 sign, 4 exponent, 3 mantissa, 7 bias, max 448
- One FP32 scale per tensor: Value = FP8 x scale

### Training
- FP8 was trained using quantization-aware training (QAT)
- FP32 was trained using simple Conv2d and pooling functions

### QONNX Export
Using brevitas "QONNX_export tutorial" and ONNX creation techniques the full models were stored and below we can see how they are mapped using netron.

## QONNX Format
### FP32
<img width="218" height="1136" alt="fp32cnn_model onnx" src="https://github.com/user-attachments/assets/342cfd72-553f-4827-9372-748acf2e56c5" />

### FP8
<img width="604" height="2448" alt="fp8cnn_model onnx" src="https://github.com/user-attachments/assets/ef3bd200-d7d4-4d89-9f04-7555b7e92aad" />

# References
https://xilinx.github.io/brevitas/v0.13.4/ - MiniFloat Quantization and ONNX Export

https://github.com/InES-HPMM/synapse/tree/main - Convert_QONNX.py to convert QONNX model to a readable representation and QONNX_Network_gen.py to extract weights from QONNX model

https://github.com/Xilinx/finn/tree/main - fold_quant_weights.py using QONNX to read weights, scales, and activations

https://github.com/NVIDIA/Model-Optimizer/tree/66422a195996351edbe8a1fdbe63353338b241b2 - fp8_exporter.py to quantize weights to FP8 using uint interpretation

https://github.com/DreamIP/haddoc2 - parseLayerParams.py functions to write VHDL code and parseNetParams.py main function to create file






