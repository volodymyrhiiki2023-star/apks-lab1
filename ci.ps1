$ErrorActionPreference = "Stop"

cargo build --release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

cargo test --release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& ".\target\release\hello.exe"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
