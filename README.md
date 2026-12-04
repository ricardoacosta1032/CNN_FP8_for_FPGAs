# CNN FP8 for FPGAs
FP8 (E4M3) CNN for the MNIST dataset on an Artix-7 FPGA. Trained using Brevitas quantization-aware training (QAT), exported model to VHDL, and built as a Vivado block design. Simulation matches the Python model with 98% accuracy, 78µs per image at 100MHz

# Part 1: Dependences
Python 3.12.3
Brevitas 0.13.4

# Part 2: Libraries
Numpy
Matplot
Torch
Torchvision
Brevitas

# Part 3: Dataset
MNIST: 60,000 training and 10,000 test images at 28x28 grayscale. Pixels are normalized to [-1, -1]

# Part 4: Models
Conv1 -> ReLU -> Max pool -> Conv2 -> ReLU -> Max pool -> fc
FP8 model uses Brevitas OCP E4M3 quantizers on the inputs and weights of every layer. One float scale per tensor.

# Part 5: Training
5 epochs, Adam optimizer, and learning rate = 0.001.

# Part 6: Verify
Check that inputs and weights are "FloatQuantTensor" and that each FP8 is 1 byte.

# Part 7: FPGA export
fp8_data_pkg.vhd: FP8 weights, 100 test images, requantize constants, expected digits, labels
fp32_data_pkg.vhd: FP32 weights, 100 test images, expected digits, labels

# Part 8: Comparison
Accuracy, Correct # of images, and weight bytes
