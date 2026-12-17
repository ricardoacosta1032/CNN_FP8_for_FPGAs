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

## Status
- [x] FP32 and FP8 models trained (Brevitas QAT)
- [x] QONNX export
- [x] VHDL data packages (weights, images, scales, expected digits)
- [ ] FPGA design
- [ ] Simulation against `EXPECTED`
- [ ] Synthesis results: LUTs, registers, BRAM, DSPs (FP8 vs FP32)

## References

Code comes from the sources below. Google Colab code and each notebook references back to these.

- [IEEE 754-2019, IEEE Standard for Floating-Point Arithmetic](https://standards.ieee.org/ieee/754/6210/)
- [Open Compute Project, OCP 8-bit Floating Point Specification (OFP8)](https://www.opencompute.org/documents/ocp-8-bit-floating-point-specification-ofp8-revision-1-0-2023-12-01-pdf-1/)
- [Open Compute Project, OCP Microscaling Formats (MX) Specification](https://www.opencompute.org/documents/ocp-microscaling-formats-mx-v1-0-spec-final-pdf/)
- [PyTorch, Datasets & DataLoaders](https://docs.pytorch.org/tutorials/beginner/basics/data_tutorial.html)
- [PyTorch, Conv2d](https://docs.pytorch.org/docs/main/generated/torch.nn.Conv2d.html)
- [PyTorch, CrossEntropyLoss](https://docs.pytorch.org/docs/main/generated/torch.nn.CrossEntropyLoss.html)
- [Scikit-learn, confusion_matrix](https://scikit-learn.org/stable/modules/generated/sklearn.metrics.confusion_matrix.html)
- [Brevitas](https://github.com/Xilinx/brevitas)
- [Brevitas, QONNX export](https://github.com/Xilinx/brevitas/blob/master/notebooks/ONNX_export_tutorial.ipynb)
- [QONNX](https://github.com/fastmachinelearning/qonnx)
- [Netron](https://github.com/lutzroeder/netron)
- [Synapse, convert_qonnx](https://github.com/InES-HPMM/synapse/blob/main/convert_qonnx.py)
- [Synapse, QONNX_Network_gen](https://github.com/InES-HPMM/synapse/blob/main/QONNX_Network_gen.py)
- [FINN, fold_quant_weights](https://github.com/Xilinx/finn/blob/main/src/finn/transformation/qonnx/fold_quant_weights.py)
- [NVIDIA, fp8_exporter](https://github.com/NVIDIA/Model-Optimizer/blob/66422a195996351edbe8a1fdbe63353338b241b2/modelopt/onnx/export/fp8_exporter.py)
- [HADDOC2, parseLayerParams](https://github.com/DreamIP/haddoc2/blob/master/lib/python/parseLayerParams.py)
- [HADDOC2, parseNetParams](https://github.com/DreamIP/haddoc2/blob/master/lib/python/parseNetParams.py)
