# One-shot, re-runnable installer for this project on Windows 11.
#   powershell -ExecutionPolicy Bypass -File setup\install.ps1
#
# Installs (all under D:\IsaacProject):
#   - Python 3.12 venv            D:\IsaacProject\env_isaaclab
#   - Isaac Sim 6.2.0 (pip)       + PyTorch 2.11 / CUDA 13.0
#   - Isaac Lab v3.0.0 (source)   D:\IsaacProject\IsaacLab
#   - UBTECH Walker TienKung URDF D:\IsaacProject\Walker_TienKung_URDF
#   - this repo's walker_e_lab package (editable)
# Requirements: NVIDIA driver >= 580.88, Windows long paths enabled, git, Python with `uv`.

$ErrorActionPreference = 'Stop'
$IsaacRoot = 'D:\IsaacProject'
$Project   = Split-Path -Parent $PSScriptRoot
$Venv      = "$IsaacRoot\env_isaaclab"
$Py        = "$Venv\Scripts\python.exe"

$env:UV_CACHE_DIR = "$IsaacRoot\.cache\uv"; $env:UV_PYTHON_INSTALL_DIR = "$IsaacRoot\.python"
$env:TEMP = "$IsaacRoot\.cache\tmp"; $env:TMP = $env:TEMP; $env:UV_HTTP_TIMEOUT = '600'
New-Item -ItemType Directory -Force $IsaacRoot, $env:TEMP | Out-Null

function Step($m) { Write-Host "`n=== $m" -ForegroundColor Cyan }

Step 'Checking NVIDIA driver'
$drv = [version](nvidia-smi --query-gpu=driver_version --format=csv,noheader).Trim()
if ($drv -lt [version]'580.88') { throw "NVIDIA driver $drv is too old; Isaac Lab 3.0 needs 580.88 or newer." }
Write-Host "driver $drv OK"

Step 'Installing uv'
python -m pip install --user -q uv
# remember the system interpreter: after the venv is activated `python` no longer has uv
$SysPy = (Get-Command python).Source
$uv = { & $SysPy -m uv @args }

Step 'Creating Python 3.12 environment'
if (-not (Test-Path $Py)) { & $uv venv --python 3.12 --seed $Venv }

Step 'Installing Isaac Sim 6.2.0 (large download)'
& $Py -c "import importlib.metadata as m, sys; sys.exit(0 if m.version('isaacsim').startswith('6.2.0') and '+cu130' in m.version('torch') else 1)" 2>$null
if ($LASTEXITCODE -ne 0) {
    & $uv pip install --python $Py "isaacsim[all,extscache]==6.2.0.0" --extra-index-url https://pypi.nvidia.com `
        --index-strategy unsafe-best-match --prerelease=allow
    & $uv pip install --python $Py -U torch==2.11.0 torchvision==0.26.0 --index-url https://download.pytorch.org/whl/cu130
} else { Write-Host 'already installed' }

Step 'Cloning Isaac Lab v3.0.0'
if (-not (Test-Path "$IsaacRoot\IsaacLab")) {
    git clone --depth 1 --branch v3.0.0 https://github.com/isaac-sim/IsaacLab.git "$IsaacRoot\IsaacLab"
}

Step 'Installing Isaac Lab into the environment'
. "$Venv\Scripts\Activate.ps1"
& "$IsaacRoot\IsaacLab\isaaclab.bat" -i
if ($LASTEXITCODE) { throw "isaaclab.bat -i failed ($LASTEXITCODE)" }

Step 'Fetching UBTECH Walker TienKung (Walker E) URDF'
if (-not (Test-Path "$IsaacRoot\Walker_TienKung_URDF")) {
    git clone --depth 1 https://github.com/UBTECH-Robot/Walker_TienKung_URDF.git "$IsaacRoot\Walker_TienKung_URDF"
}

Step 'Installing walker_e_lab (editable)'
& $uv pip install --python $Py -e "$Project\source\walker_e_lab"

Write-Host "`nDone. Next: .\scripts\convert_walker_e.ps1, then .\scripts\train.ps1" -ForegroundColor Green
