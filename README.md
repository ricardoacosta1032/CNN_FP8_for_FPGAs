# Overview
Coding in Python, FP8 (E4M3) and FP32 CNNs using the MNIST dataset was turned into VHDL format. The FP8 model was trained using Brevitas quantization-aware training (QAT). Both models were exported to QONNX format. From QONNX nodes (For FP8: FloatQuant, for FP32: Conv and MatMul): weights, activations, and scales were stored and VHDL files containing the information was created.

Notebook: [FP8_Brevitas_QONNX.ipynb](FP8_Brevitas_QONNX.ipynb)

Notebook: [Open in Colab](https://colab.research.google.com/github/ricardoacosta1032/CNN_FP8_for_FPGAs/blob/main/FP8_Brevitas_QONNX.ipynb)

## Dependencies
Python 3.13

Brevitas 0.13.4

Qonnx 1.0.0

Onnxscript 0.7.2

Onnxoptimizer 0.4.2

Netron 9.4.0

## Pipeline
Setup Device and Dataset -> Setup FP32 and FP8 Models -> Train FP32 and FP8 Models -> Export Models as QONNX -> QONNX to VHDL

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






