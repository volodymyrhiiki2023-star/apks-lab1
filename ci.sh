#!/usr/bin/env bash
set -euo pipefail

cargo build --release
cargo test --release
./target/release/hello
