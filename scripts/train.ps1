# Train Walker E to walk with PPO (RSL-RL) in Isaac Sim.
#   .\scripts\train.ps1                       flat ground, Isaac Sim window open
#   .\scripts\train.ps1 -Headless             no window (much faster)
#   .\scripts\train.ps1 -Task WalkerE-Velocity-Rough -NumEnvs 512
param(
    [string]$Task = 'WalkerE-Velocity-Flat',
    [int]$NumEnvs = 256,
    [int]$MaxIterations = 0,
    [switch]$Headless,
    [switch]$Resume
)

. "$PSScriptRoot\..\setup\env.ps1"
$a = @('train', '--rl_library', 'rsl_rl', '--task', $Task, '--num_envs', $NumEnvs)
if ($MaxIterations -gt 0) { $a += @('--max_iterations', $MaxIterations) }
# Isaac Lab 3.0 runs headless when no visualizer is given (there is no --headless flag)
if (-not $Headless) { $a += @('--viz', 'kit') }
if ($Resume) { $a += '--resume' }
$a += 'physics=isaacsim_physx'

# logs/ is written relative to the current directory: keep it inside the project
Push-Location $ProjectRoot
try { isaaclab @a } finally { Pop-Location }
