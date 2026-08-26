# Third-party notices

## CUFSM

The finite-strip equations and function decomposition in this C# implementation were derived from the MATLAB CUFSM source in `thinwalled/cufsm-git`, which is distributed under the MIT License.

Copyright (c) 2023 Benjamin W. Schafer.

The complete notice is included at `licenses/CUFSM-MIT.txt`.

## Math.NET Numerics 5.0.0

The standalone application uses Math.NET Numerics for managed matrix factorisation and eigendecomposition. Math.NET Numerics is distributed under the MIT License.

Copyright (c) 2002-2022 Math.NET.

The complete notice is included at `licenses/MATHNET-MIT.txt`.

## pyCUFSM

pyCUFSM (LGPL-3.0) is used only by the optional validation script to generate the historical Python reference result. It is not linked, copied, or required by the C# application at build or run time. The C# equations were implemented from the MIT-licensed MATLAB CUFSM source and checked numerically against pyCUFSM.
