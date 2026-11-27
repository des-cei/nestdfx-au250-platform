#!/usr/bin/env bash
set -eu

if [ "$#" -ne 1 ] || [ ! -f "$1" ]; then
    echo "Usage: $0 <matching-ddr-scale-partial.bin>" >&2
    exit 2
fi
script_dir=$(cd -- "$(dirname -- "$0")" && pwd)

for i in $(seq 1 50); do
    printf '\n================ RUN %s ================\n' "$i"
    "$script_dir/ddr_scale_hls" "$1" 7 1024
done
