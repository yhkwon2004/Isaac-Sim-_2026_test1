# Dot-source this in PowerShell before running anything:   . .\setup\env.ps1
# Activates the Isaac Lab Python environment and keeps every cache on D: (C: is nearly full).

$ErrorActionPreference = 'Stop'
$Global:IsaacRoot   = 'D:\IsaacProject'
$Global:ProjectRoot = Split-Path -Parent $PSScriptRoot
$Global:IsaacLabDir = Join-Path $IsaacRoot 'IsaacLab'
$Global:VenvDir     = Join-Path $IsaacRoot 'env_isaaclab'

$env:UV_CACHE_DIR          = Join-Path $IsaacRoot '.cache\uv'
$env:UV_PYTHON_INSTALL_DIR = Join-Path $IsaacRoot '.python'
$env:PIP_CACHE_DIR         = Join-Path $IsaacRoot '.cache\pip'
$env:TEMP                  = Join-Path $IsaacRoot '.cache\tmp'
$env:TMP                   = $env:TEMP
$env:WARP_CACHE_PATH       = Join-Path $IsaacRoot '.cache\warp'
New-Item -ItemType Directory -Force $env:TEMP, $env:WARP_CACHE_PATH | Out-Null

if (-not (Test-Path "$VenvDir\Scripts\Activate.ps1")) {
    throw "Python environment not found at $VenvDir. Run setup\install.ps1 first."
}
. "$VenvDir\Scripts\Activate.ps1"
$env:ISAACLAB_PATH = $IsaacLabDir
Write-Host "Isaac Lab env active: $(python --version)  ($VenvDir)" -ForegroundColor Green
