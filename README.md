# CNN FP8 for FPGAs
FP8 (E4M3) and FP32 CNNs for the MNIST dataset on an Artix-7 FPGA. The FP8 model was trained using Brevitas quantization-aware training (QAT). Both models were exported from Colab as a VHDL file and a Vivado block design can run either at 100MHz.

Notebook: [FP_Models.ipynb](FP_Models.ipynb)

## Part 1: Dependencies
Python 3.12.3

Brevitas 0.13.4

Vivado 2025.2

## Part 2: Libraries
Numpy

Matplotlib

Torch

Torchvision

Brevitas

Seaborn

## Part 3: Dataset
MNIST: 60,000 training and 10,000 test images at 28x28 grayscale.

## Part 4: Models
Conv1 -> ReLU -> Max pool -> Conv2 -> ReLU -> Max pool -> fc
FP8 model uses Brevitas OCP E4M3 quantizers on the inputs and weights of every layer. One float scale per tensor.

## Part 5: Training
5 epochs, Adam optimizer, and learning rate = 0.001.

<img width="523" height="296" alt="image" src="https://github.com/user-attachments/assets/1535c325-8eda-4309-b3a7-0767af7cb257" />

<img width="524" height="291" alt="image" src="https://github.com/user-attachments/assets/78897142-b6db-4ace-8555-8e0efc777f13" />

<img width="596" height="522" alt="image" src="https://github.com/user-attachments/assets/66a7b3dd-0098-48ee-b438-95c916765c6f" />

## Part 6: Verify
Check that inputs and weights are "FloatQuantTensor" and that each FP8 is 1 byte.

## Part 7: FPGA export
cnn_data_fp8.vhd: FP8 weights, 100 test images, requantization, expected digits, labels

cnn_datafp32.vhd: FP32 weights, 100 test images, expected digits, labels

## Part 8: Comparison
Accuracy, Correct # of images, and weight bytes

# FPGA design
## Hardware
- **Board:** Digilent Nexys A7-100T (AMD Artix-7, part xc7a100tcsg324-1)
- **Tool:** AMD Vivado 2025.2
- **Clock:** 100 MHz

Available on the chip:

| LUTs | Registers | Muxes | BRAM | DSPs | IOB |
| ------ | ------- | ------ | --- | --- | --- |
| 63,400 | 126,800 | 31,700 | 135 | 240 | 210 |

## Block Design
<img width="815" height="559" alt="image" src="https://github.com/user-attachments/assets/1d03446e-b341-44e1-b296-781675c7f276" />

## Code Design
Block design can run both formats (FP32 and FP8). Model data comes from .vhd file generated from Colab.

| Block | Source | Job |
| --- | --- | --- |
| `run_0` | `run.vhd` | Button, switches and LEDs; runs all images and counts correct image classificication |
| `cnn_0` | `cnn.vhd` | conv1 → ReLU → max pool → conv2 → ReLU → max pool → fc → largest score |
| `cnn_data_0` | `cnn_data_fp8.vhd` or `cnn_data_fp32.vhd` (from Colab) | Weights and the 100 test images, stored in ROM |
| `floating_point_0` | AMD Floating-Point (Multiply) | FP32 multiply |
| `floating_point_1` | AMD Floating-Point (Add) | FP32 add |

**Arithmetic**
- **FP8 (E4M3):** Weights and activations are FP8 codes. Products are exact, the sum uses a 48-bit accumulator, and results are rounded back to FP8 with thresholds computed in Colab with ReLU activation function.
- **FP32:** Uses multiply and add in the AMD Floating-Point IP.

## Using the board
| Control | Action |
| --- | --- |
| SW6–SW0 | Image number (0–99) |
| SW7 down + BTNC | Run one image. LED3–LED0 = predicted digit |
| SW7 up + BTNC | Run all 100 images. LED7 = done, LED6–LED0 = number correct |

# Simulation
<img width="1371" height="105" alt="image" src="https://github.com/user-attachments/assets/b2dd004e-50f9-4346-b3ff-97eed155de39" />

If we zoom in on the LED values for each SW we get the correct answers, but from this image we could look at all the values that produced zeros and match them with what Colab produces.


# Results (100 test images on chip, post implementation)
## FP8
### Synthesis, Implementation, and Bitstream Generation 
About 3 minutes

### Utilization
<img width="578" height="69" alt="Screenshot 2026-12-05 170537" src="https://github.com/user-attachments/assets/a5475a14-8da3-4d72-9932-0f5a431be372" />

## FP32
### Synthesis, Implementation, and Bitstream Generation 
About 4 minutes

### Utilization
<img width="577" height="70" alt="image" src="https://github.com/user-attachments/assets/67574f84-d7b4-44c2-a5ed-e1fdde7373bf" />

| After implementation | FP8 | FP32 | Improvement |
| --- | --- | --- | --- |
| LUTs | 937 | 1,541 | 1.6× |
| Registers | 255 | 855 | 3.4x× |
| BRAM | 25.5 | 73 | 2.9× |
| DSPs | 3 | 6 | 2× |

| Accuracy | FP8 | FP32 |
| --- | --- | --- |
| Python, 10,000 images | 97.42% | 97.47% |
| Python, 100 images | 98 / 100 | 99 / 100 |
| FPGA, 100 images | 98 / 100 | 99 / 100 |
| Weight storage | 2,324 bytes | 9,296 bytes |

# References
https://xilinx.github.io/brevitas/v0.13.4/ - MiniFloat Quantization and ONNX Export

https://github.com/InES-HPMM/synapse/tree/main - Convert_QONNX.py to convert QONNX model to a readable representation and QONNX_Network_gen.py to extract weights from QONNX model

https://github.com/Xilinx/finn/tree/main - fold_quant_weights.py using QONNX to read weights, scales, and activations

https://github.com/NVIDIA/Model-Optimizer/tree/66422a195996351edbe8a1fdbe63353338b241b2 - fp8_exporter.py to quantize weights to FP8 using uint interpretation

https://github.com/DreamIP/haddoc2 - parseLayerParams.py functions to write VHDL code and parseNetParams.py main function to create file






