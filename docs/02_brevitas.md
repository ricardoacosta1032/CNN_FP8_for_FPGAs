# Brevitas Quantization Aware Training
## Classes
### OCPFP8Weight - FP-Bitwidth-Standard-Weight-Scaling-Float
- FP: Floating-point quantizer (MiniFloat)
- Bitwidth: FP8e4m3Mixin
- Standard: OCP
- Weight: Quantizes weights
- Per Tensor: Once scale for tensor
- Float: Scale is a float
### OCPFP8Act - FP-Bitwidth-Standard-Activation-Scaling-Float
- FP: Floating-point quantizer (Minifloat)
- Bitwidth: FP8e4m3Mixin
- Standard: OCP
- Weight: Quantizes activation
- Per Tensor: Once scale for tensor
- Float: Scale is a float

Each conv and fc layer uses both:
```python
qnn.QuantConv2d(1, 4, kernel_size=3, bias=False, weight_quant=OCPFP8Weight, input_quant=OCPFP8Act)
```

## Quantization
Every layer multiples FP8 inputs x FP8 weights.
- During forward pass: Values are divided by the scale, rounded to E4M3, and multiplied back by the scale.
- ReLU and max-pool stay as FP32 working with FP8 bits. 
- Quantization Aware Training (QAT): Rounding occurs in every training step, so weights learn working in FP8.

## References
- Brevitas, (https://github.com/Xilinx/brevitas)
