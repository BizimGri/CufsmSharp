#!/usr/bin/env bash
set -euo pipefail

project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
runtime="${1:-osx-arm64}"
output_dir="$project_dir/publish/$runtime"

dotnet publish "$project_dir/src/Cufsm.Cli/Cufsm.Cli.csproj" \
  -c Release \
  -r "$runtime" \
  --self-contained true \
  -p:PublishSingleFile=true \
  -p:DebugType=None \
  -p:DebugSymbols=false \
  -o "$output_dir"

cp "$project_dir/README.md" "$output_dir/README.md"
cp "$project_dir/README.tr.md" "$output_dir/README.tr.md"
cp "$project_dir/LICENSE" "$output_dir/LICENSE"
cp "$project_dir/THIRD_PARTY_NOTICES.md" "$output_dir/THIRD_PARTY_NOTICES.md"
mkdir -p "$output_dir/licenses"
cp "$project_dir/licenses/CUFSM-MIT.txt" "$output_dir/licenses/CUFSM-MIT.txt"
cp "$project_dir/licenses/MATHNET-MIT.txt" "$output_dir/licenses/MATHNET-MIT.txt"

echo "$output_dir"
