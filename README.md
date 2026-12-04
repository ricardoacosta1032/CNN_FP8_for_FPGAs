# CNN_FP8
FP8 (E4M3) CNN for the MNIST dataset on an Artix-7 FPGA. Trained using Brevitas quantization-aware training (QAT), exported model to VHDL, and built as a Vivado block design. Simulation matches the Python model with 98% accuracy, 78µs per image at 100MHz
