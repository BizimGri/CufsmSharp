# CufsmSharp

[![CI](https://github.com/BizimGri/CufsmSharp/actions/workflows/ci.yml/badge.svg)](https://github.com/BizimGri/CufsmSharp/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![.NET 10](https://img.shields.io/badge/.NET-10.0-512BD4)](https://dotnet.microsoft.com/)

An independent C# implementation of the elastic finite-strip signature-curve path used by [`EurocodeFunctions_V05/V02/Main.py`](https://github.com/CagatayAlica/EurocodeFunctions_V05). It analyzes the original lipped C-section example under axial compression and major-axis bending without requiring Python, MATLAB, pyCUFSM, or any of the source repositories at run time.

Türkçe açıklama için [README.tr.md](README.tr.md) dosyasına bakın.

> [!IMPORTANT]
> CufsmSharp currently reproduces a focused historical analysis path; it is not a complete port of CUFSM or EurocodeFunctions. Results are elastic buckling results and require independent engineering review before design use.

## Why this project exists

The original Python project vendors a historical snapshot of [pyCUFSM](https://github.com/brookshsmith/pyCUFSM), which is itself a Python port of the MATLAB [CUFSM](https://github.com/thinwalled/cufsm-git) project. CufsmSharp preserves the `Main.py` calculation used by that project in a distributable, managed C# codebase and supplies machine-readable evidence that the numerical results remain equivalent within a declared tolerance.

The default run reproduces:

- S350 material (`fy = 350 MPa`, `fu = 420 MPa`);
- a 140 × 45 × 10 × 1.2 mm lipped C-section with a 2.5 mm inside radius;
- axial-compression and major-axis-bending signature curves;
- 74 half-wavelengths and the first 10 positive eigenvalues at each length;
- JSON, CSV, SVG, and text outputs.

## Quick start

Install the [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0), then run:

```bash
dotnet run --project src/Cufsm.Cli/Cufsm.Cli.csproj -c Release -- \
  --output artifacts/csharp
```

Custom section example:

```bash
dotnet run --project src/Cufsm.Cli/Cufsm.Cli.csproj -c Release -- \
  --web 140 --flange 45 --lip 10 --thickness 1.2 --radius 2.5 \
  --rotation 270 --fy 350 --fu 420 --output artifacts/custom
```

Use `--help` for all options. The command writes:

- `csharp_results.json` — complete numeric results and the first 10 modes;
- `csharp_axial.csv` and `csharp_bending.csv` — signature-curve data;
- `csharp_axial.svg` and `csharp_bending.svg` — dependency-free plots;
- `summary.txt` — critical-mode summary.

Prebuilt self-contained binaries are available from [GitHub Releases](https://github.com/BizimGri/CufsmSharp/releases). To publish a local macOS Apple Silicon binary:

```bash
./scripts/publish.sh
./publish/osx-arm64/Cufsm.Cli --output ./standalone-results
```

## Validation result

The committed regression reference was generated from the unchanged historical Python execution path. CufsmSharp compares 47 section nodes, 13 section properties, 94 nodal stresses, 148 signature points, and 1,480 eigenvalues.

| Check | Compared values | Maximum relative difference | Result |
|---|---:|---:|:---:|
| Axial signature curve | 74 | 0.003377% | PASS |
| Bending signature curve | 74 | 0.004147% | PASS |
| First 10 modes at every length | 1,480 | 0.005029% | PASS |
| Critical mode and half-wavelength | 4 | same sampled point | PASS |

Bitwise identity is not expected because SciPy and Math.NET use different generalized-eigenvalue implementations. The regression tolerance is 0.01%; the largest observed difference is roughly half that tolerance and does not change any selected critical half-wavelength.

Run the self-contained C# regression test with:

```bash
dotnet run --project tests/Cufsm.Tests/Cufsm.Tests.csproj -c Release -- \
  artifacts/reference/python_reference.json
```

The complete source-to-source validation additionally needs sibling checkouts of all three upstream repositories and the pinned historical Python environment:

```bash
./scripts/validate.sh
```

See [Validation](docs/VALIDATION.md) for the English summary and [the detailed Turkish report](docs/REPORT_TR.md) for the full audit.

## Scope and limitations

Implemented scope: a lipped C-section, simply supported finite strips, one longitudinal term (`m = 1`), elastic signature curves, axial compression, and major-axis bending as exercised by the historical `Main.py`.

Not yet implemented: Eurocode effective-section/resistance calculations, U/Omega section generators, springs, user constraints, general boundary conditions, constrained finite-strip modal bases, and mode-shape visualization.

## Source lineage and licenses

- [`CagatayAlica/EurocodeFunctions_V05`](https://github.com/CagatayAlica/EurocodeFunctions_V05) — historical calling application and validation reference.
- [`brookshsmith/pyCUFSM`](https://github.com/brookshsmith/pyCUFSM) — Python comparison implementation; used only by optional validation tooling and not linked into CufsmSharp.
- [`thinwalled/cufsm-git`](https://github.com/thinwalled/cufsm-git) — MIT-licensed MATLAB CUFSM source from which the finite-strip equations and decomposition were implemented.
- [Math.NET Numerics](https://github.com/mathnet/mathnet-numerics) — MIT-licensed matrix factorization and eigendecomposition library.

CufsmSharp is released under the [MIT License](LICENSE). Upstream notices and the exact third-party relationship are documented in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md); retained license texts are under [`licenses/`](licenses/).

Contributions are welcome; read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request. For research citation metadata, see [CITATION.cff](CITATION.cff).
