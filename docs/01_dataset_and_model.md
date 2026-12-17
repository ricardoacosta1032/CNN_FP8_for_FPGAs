# Dataset and Model 
## Dataset 
### MNIST 
- 60,000 training and 10,000 test images of handwritten digits (0-9)
- 28x28 grayscale images
- Pixels are normalized to -1...1
- Batches:
  - Training: 64 images per batch (60,000 / 64 = 938)
  - Test: 1,000 images per batch (10,000 / 1,000 = 10)

## Model
Both models (FP32 and FP8) have the same layers and no bias. The FP8 model replaces Conv2D and Linear with Brevitas QuantConv2D and QuantLinear (see [02 Brevitas](02_brevitas.md)).

| Layer | Operation | Weight shape (out, in, kH, kW) | Weights | Output shape |
| --- | --- | --- | --- | --- |
| Input | — | — | — | 1×28×28 |
| conv1 | 3×3 convolution, stride 1, no padding | 4×1×3×3 | 36 | 4×26×26 |
| ReLU | max(0, x) | — | — | 4×26×26 |
| pool1 | 2×2 max pooling, stride 2 | — | — | 4×13×13 |
| conv2 | 3×3 convolution, stride 1, no padding | 8×4×3×3 | 288 | 8×11×11 |
| ReLU | max(0, x) | — | — | 8×11×11 |
| pool2 | 2×2 max pooling, stride 2 | — | — | 8×5×5 |
| flatten | 8·5·5 | — | — | 200 |
| fc | fully connected | 10×200 | 2,000 | 10 |
| **Total** | | | **2,324** | |

The predicted digit comes from the largest index of the 10 outputs.

## Training
- Loss: CrossEntropyLoss
- Optimizer: Adam
- Learning rate: 0.001
- Batch size: 64
- Epochs: 5

## References
- Pytorch, Datasets & DataLoaders (https://docs.pytorch.org/tutorials/beginner/basics/data_tutorial.html)
- Pytorch, Conv2D (https://docs.pytorch.org/docs/main/generated/torch.nn.Conv2d.html)
