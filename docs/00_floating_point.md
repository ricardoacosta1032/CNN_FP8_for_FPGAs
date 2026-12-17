# Floating Point Representations
This project compares FP32 and FP8. FP16 and FP4 are included for comparison.

## FP32 (IEEE 754 binary32)
- Bit Layout: 1 sign, 8 exponent (bias 127), and 23 mantissa bits
- Formula: $(-1)^s \cdot (1 + m/2^{23}) \cdot 2^{e-127}$
- Values: Between ±3.4 × 10³⁸

## FP16 (IEEE 754 binary16)
- Bit Layout: 1 sign, 5 exponent (bias 15), and 10 mantissa bits
- Formula: $(-1)^s \cdot (1 + m/2^{10}) \cdot 2^{e-15}$
- Values: Between ±65,504

## FP8 (OCP E4M3)
- Bit Layout: 1 sign, 4 exponent (bias 7), and 3 mantissa bits
- Formula: $(-1)^s \cdot (1 + m/8) \cdot 2^{e-7}$
- Values: Between ±448

## FP4 (OCP E2M1)
- Bit Layout: 1 sign, 2 exponent (bias 1), and 1 mantissa bit
- Formula: $(-1)^s \cdot (1 + m/2) \cdot 2^{e-1}$
- Values: Between ±6

The formulas above are for normal numbers. When e = 0 the number is treated as subnormal.

$$(-1)^s \cdot \frac{m}{2^{M}} \cdot 2^{1-\text{bias}}$$

## Scale
For FP8 and FP4 (small range) each tensor needs to be divided by a scale (FP32) before rounding to bring the value into the range:

Real value = FP8/FP4 value x scale

Each tensor has one FP32 scale. 

## References
- [IEEE 754-2019, *IEEE Standard for Floating-Point Arithmetic*] (https://standards.ieee.org/ieee/754/6210/)
- [Open Compute Project, *OCP 8-bit Floating Point Specification (OFP8)*] (Rev. 1.0, 2023 https://www.opencompute.org/documents/ocp-8-bit-floating-point-specification-ofp8-revision-1-0-2023-12-01-pdf-1/)
- [Open Compute Project, *OCP Microscaling Formats (MX) Specification*] (v1.0, 2023 https://www.opencompute.org/documents/ocp-microscaling-formats-mx-v1-0-spec-final-pdf/)

