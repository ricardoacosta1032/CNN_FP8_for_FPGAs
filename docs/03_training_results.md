# Training
Both models are trained the same way, but FP8 uses a quantizer.

## Training Loop
1. Train for each batch
2. Test by running all test images with no weight
3. Each epoch averages (used for plots)

## Results

| Epoch | FP32 train loss | FP8 train loss | FP32 test acc. | FP8 test acc. |
| --- | --- | --- | --- | --- |
| 1 | 0.4574 | 0.4617 | 95.00% | 94.97% |
| 2 | 0.1568 | 0.1602 | 96.63% | 96.53% |
| 3 | 0.1209 | 0.1239 | 97.03% | 96.98% |
| 4 | 0.1006 | 0.1024 | 97.43% | 97.33% |
| 5 | 0.0878 | 0.0890 | **97.47%** | **97.45%** |

## Loss Curves

| FP32 | FP8 |
| --- | --- |
| ![FP32 loss](../images/FP32/FP32_Cross_Entropy_Loss.png) | ![FP8 loss](../images/FP8/FP8_Cross_Entropy_Loss.png) |

- Cross entropy loss: Measures how positive the model is in the correct digit.

## Accuracy Curves

| FP32 | FP8 |
| --- | --- |
| ![FP32 accuracy](../images/FP32/FP32_Accuracy_Curve.png) | ![FP8 accuracy](../images/FP8/FP8_Accuracy_Curve.png) |

- Accuracy: Measures how correct the model is.

## Confusion Matrices

| FP32 | FP8 |
| --- | --- |
| ![FP32 confusion matrix](../images/FP32/FP32_Confusion_Matrix.png) | ![FP8 confusion matrix](../images/FP8/FP8_Confusion_Matrix.png) |

- Rows are true digits and columns are predicted digits. Diagonal counts correct answers, so every other cell is incorrect

## References
- [Pytorch, CrossEntropyLoss] (https://docs.pytorch.org/docs/main/generated/torch.nn.CrossEntropyLoss.html)
- [Scikit-learn, confusion_matrix] (https://scikit-learn.org/stable/modules/generated/sklearn.metrics.confusion_matrix.html)
