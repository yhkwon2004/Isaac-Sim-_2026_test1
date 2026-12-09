# Watch the latest trained Walker E policy in an Isaac Sim window.
#   .\scripts\play.ps1
#   .\scripts\play.ps1 -Task WalkerE-Velocity-Rough -NumEnvs 16
param(
    [string]$Task = 'WalkerE-Velocity-Flat',
    [int]$NumEnvs = 16,
    [string]$Checkpoint = 'latest'
)

. "$PSScriptRoot\..\setup\env.ps1"
Push-Location $ProjectRoot
try {
    isaaclab play --rl_library rsl_rl --task $Task --num_envs $NumEnvs --checkpoint $Checkpoint `
        --viz kit physics=isaacsim_physx
} finally { Pop-Location }
