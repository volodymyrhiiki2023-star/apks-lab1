$ErrorActionPreference = "Stop"
$fail = $false

function Check([bool]$Ok, [string]$Label) {
    if ($Ok) {
        Write-Output "PASS: $Label"
    } else {
        Write-Output "FAIL: $Label"
        $script:fail = $true
    }
}

$projectFiles = (Test-Path "Cargo.toml") -and (Test-Path "src/main.rs") -and (Test-Path "src/lib.rs") -and (Test-Path "tests/basic.rs")
Check $projectFiles "project files"

$agent = Test-Path ".github/agents/build-engineer.agent.md"
Check $agent "build-engineer agent"

$gitignoreEntries = (Test-Path ".gitignore") -and
    ((Get-Content ".gitignore" -ErrorAction Stop) -contains "target/") -and
    ((Get-Content ".gitignore" -ErrorAction Stop) -contains "**/*.rs.bk")
Check $gitignoreEntries ".gitignore entries"

$workflow = ""
if (Test-Path ".github/workflows/ci.yml") {
    $workflow = Get-Content ".github/workflows/ci.yml" -Raw
}
$matrix = $workflow.Contains("ubuntu-latest") -and $workflow.Contains("windows-latest") -and $workflow.Contains("macos-latest")
Check $matrix "three-platform CI matrix"

$scriptsOnly = $workflow.Length -gt 0 -and
    -not [regex]::IsMatch($workflow, "(?m)^\s*(cargo\s+(build|test)|cargo\s+(build|test))")
Check $scriptsOnly "CI invokes scripts only"

$scripts = (Test-Path "ci.sh") -and (Test-Path "ci.ps1") -and (Test-Path "scripts/check.sh")
Check $scripts "build and check scripts"

if ($fail) { exit 1 }
