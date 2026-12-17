# QONNX -> VHDL
Input: Both exported QONNX files (fp8cnn_model.onnx" and fp32cnn_model.onnx) and N_IMAGES # of test images.
Output: 2 VHDL packages (cnn_matrix_fp8_pkg.vhd and cnn_matrix_fp32_pkg.vhd which holds weights, images, scales, expected numbers and labels.

```mermaid
flowchart LR
  A[.onnx files] --> B[ModelWrapper]
  B --> C[get_fp8_weights<br/>w8, s_w, s_in]
  B --> D[get_fp32_weights<br/>w32]
  B --> E[get_fp8_images<br/>img8]
  C --> F[fp8_codes / fp32_codes<br/>M8]
  D --> F
  E --> F
  F --> G[HADDOC2 writer<br/>.vhd packages]
```

1. Load graph: ModelWrapper allows to use functions to use ONNX graph (get_initializer, make_empty_exec_context, etc)
2. FP8 weights and scales: Node by node it strictly visits FloatQuant storing weights (constants), activations, and scales
3. FP32 weights: Reads weight of each Conv and MatMul node.
4. Test images and test labels: N_IMAGES gives the # of images of the test set, labels, and each predicted digit
5. FP8 images: Using N_IMAGES, finds FloatQuant nodes where the input is 0 (image) for each image.
6. fp8_codes and fp32_codes: Reads bits as unsigned integers for VHDL conversion
7. Writing VHDL: Each unsigned integer is turned into a bit string

### VHDL Package Contents
| Constant | FP8 file | FP32 file | Index |
| --- | --- | --- | --- |
| `N_BITS` | 8 | 32 | — |
| `N_IMAGES` | 100 | 100 | — |
| `W1` | 36 × 8 bits | 36 × 32 bits | out·9 + row·3 + col |
| `W2` | 288 × 8 bits | 288 × 32 bits | out·36 + in·9 + row·3 + col |
| `WF` | 2,000 × 8 bits | 2,000 × 32 bits | digit·200 + ch·25 + row·5 + col |
| `IMAGES` | 78,400 × 8 bits | 78,400 × 32 bits | image·784 + row·28 + col |
| `M` | 2 × FP32 | — | 1 = conv1→conv2, 2 = conv2→fc |
| `EXPECTED` | FP8 model's digits | FP32 model's digits | image |
| `LABELS` | true digits | true digits | image |

## References
Synapse, convert_qonnx (https://github.com/InES-HPMM/synapse/blob/main/convert_qonnx.py)
Synapse, QONNX_Network_gen (https://github.com/InES-HPMM/synapse/blob/main/QONNX_Network_gen.py)
Finn, fold_quant_weights (https://github.com/Xilinx/finn/blob/main/src/finn/transformation/qonnx/fold_quant_weights.py)
NVIDIA, fp8_exporter (https://github.com/NVIDIA/Model-Optimizer/blob/66422a195996351edbe8a1fdbe63353338b241b2/modelopt/onnx/export/fp8_exporter.py)
Haddoc2, parseLayerParams (https://github.com/DreamIP/haddoc2/blob/master/lib/python/parseLayerParams.py)
Haddoc2, parseNetParams (https://github.com/DreamIP/haddoc2/blob/master/lib/python/parseNetParams.py)
