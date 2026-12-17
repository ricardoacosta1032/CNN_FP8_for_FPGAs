# QONNX
## ONNX vs QONNX
- ONNX is a file format for neural networks. It is a graph of nodes (Conv, ReLU, MatMul) connected by tensors. 
- QONNX is ONNX plus extra operators used for quantization (IntQuant, FloatQuant, etc) 
- This project uses the FloatQuant node allowing to map FP8 E4M3

## FloatQuant node

| Input | Meaning | Value in this project |
| --- | --- | --- |
| 0 `X` | Tensor to quantize (weights or a layer input) | — |
| 1 `scale` | Scale (one number per tensor) | $s_w$ or $s_{in}$ |
| 2 `exponent_bitwidth` | Exponent bits | 4 |
| 3 `mantissa_bitwidth` | Mantissa bits | 3 |
| 4 `exponent_bias` | Exponent bias | 7 |
| 5 `max_val` | Largest value | 448 |

## Graphs

| FP32 | FP8 |
| --- | --- |
| <img src="../images/FP32/fp32cnn_model.onnx.png" width="200"/> | <img src="../images/FP8/fp8cnn_model.onnx.png" width="300"/> |

### FP32
Conv -> ReLU -> MaxPool -> Conv -> ReLU -> MaxPool -> Reshape -> MatMul
- ONNX (No FloatQuant nodes)
- Weights are initializers to Conv and MatMul nodes. 

### FP8
2 FloatQuant -> Conv -> ReLU -> MaxPool -> 2 FloatQuant -> Conv -> ReLU -> MaxPool -> Reshape -> 2 FloatQuant (Transposed) -> MatMul
- 2 FloatQuant nodes:
  - Weight quantizer: Initializers are constant
  - Activation quantizer: Initializers come from previous node changing with every image

## References 
- QONNX, (https://github.com/fastmachinelearning/qonnx)
- Brevitas, QONNX export (https://github.com/Xilinx/brevitas/blob/master/notebooks/ONNX_export_tutorial.ipynb)
- Netron, (https://github.com/lutzroeder/netron)

