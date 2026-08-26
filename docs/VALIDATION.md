# Validation and provenance

## Outcome

CufsmSharp reproduces the current `Main.py` execution path on the `V02` branch of `CagatayAlica/EurocodeFunctions_V05` within the declared 0.01% numerical tolerance. The selected local and distortional critical half-wavelengths are identical at all four reported minima.

The audit used these source snapshots:

| Source | Branch / commit | Role |
|---|---|---|
| [`CagatayAlica/EurocodeFunctions_V05`](https://github.com/CagatayAlica/EurocodeFunctions_V05) | `V02` / `b045bdb` | Historical application and reference inputs |
| [`brookshsmith/pyCUFSM`](https://github.com/brookshsmith/pyCUFSM) | `master` / `955fcc9` | Python implementation comparison |
| [`thinwalled/cufsm-git`](https://github.com/thinwalled/cufsm-git) | `main` / `d16e281` | MATLAB equations used for the C# implementation |

## Dependency finding

The old application imports `strip` and `stress_gen` from its vendored `FSA.pycufsm` package. Normalized file hashes show that the embedded package is a mixed historical pyCUFSM snapshot, despite its stale `_version.py` value of `0.1.3`. pyCUFSM identifies itself as a port of MATLAB CUFSM, and the relevant function decomposition maps directly to CUFSM routines such as `stripmain.m`, `klocal.m`, `kglocal.m`, `trans.m`, and `assemble.m`.

The C# runtime does not load or call Python, MATLAB, pyCUFSM, or the old repository. Its only application dependency is MIT-licensed Math.NET Numerics.

## Numerical comparison

| Check | Count | Maximum difference | Result |
|---|---:|---:|:---:|
| Section coordinates | 94 scalars | `2.842e-14 mm` absolute | PASS |
| Section properties | 13 | `5.960e-08` absolute | PASS |
| Axial nodal stress | 47 | `8.922e-15` relative | PASS |
| Bending nodal stress | 47 | `8.922e-15` relative | PASS |
| Axial signature curve | 74 | `3.377e-05` relative | PASS |
| Bending signature curve | 74 | `4.147e-05` relative | PASS |
| First 10 modes at every length | 1,480 | `5.029e-05` relative | PASS |
| Critical mode and half-wavelength | 4 | Same sampled point | PASS |

The largest relative eigenvalue difference is `0.005029%`. Exact floating-point identity is not expected because SciPy and Math.NET use different generalized-eigenvalue solution paths and the longest-strip matrices become poorly conditioned. The observed difference is about half the `0.01%` regression tolerance and does not change the engineering conclusions for this example.

## Reproduction

Fast, source-independent C# regression:

```bash
dotnet run --project tests/Cufsm.Tests/Cufsm.Tests.csproj -c Release -- \
  artifacts/reference/python_reference.json
```

Full source audit, with the three upstream repositories checked out beside this repository and a compatible Python environment available:

```bash
./scripts/validate.sh
```

Machine-readable evidence is committed under `artifacts/reference/` and `artifacts/comparison/`. The more detailed Turkish audit is available in [`REPORT_TR.md`](REPORT_TR.md).
