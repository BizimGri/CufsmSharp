# MATLAB-compiled CUFSM comparison

Overall: **PASS**

The official CUFSM v5.66 Apple-silicon build was compiled with MATLAB R2025b. Its `analysis/` Git tree is identical to the current checked-out CUFSM main commit recorded in the JSON summary.

| Case | Comparison | Signature max relative error | First 10 modes max relative error | Historical minima | Status |
|---|---|---:|---:|:---:|:---:|
| Axial | Python vs MATLAB | 1.492e-05 | 1.492e-05 | same | PASS |
| Axial | C# vs MATLAB | 2.694e-05 | 2.694e-05 | same | PASS |
| Bending | Python vs MATLAB | 2.312e-05 | 2.402e-05 | same | PASS |
| Bending | C# vs MATLAB | 1.836e-05 | 2.627e-05 | same | PASS |
