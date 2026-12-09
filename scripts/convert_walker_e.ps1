# Convert UBTECH's Walker TienKung URDF into the USD the training tasks load.
#   .\scripts\convert_walker_e.ps1          convert only
#   .\scripts\convert_walker_e.ps1 -View    convert and open the robot in an Isaac Sim window
param([switch]$View)

. "$PSScriptRoot\..\setup\env.ps1"
$urdfRepo = "$IsaacRoot\Walker_TienKung_URDF"
$urdf     = "$urdfRepo\urdf\tiangong2.0_pro_urdf.urdf"
$out      = "$ProjectRoot\source\walker_e_lab\src\walker_e_lab\assets\data\walker_e"

$extra = @()
if ($View) { $extra = @('--viz', 'kit') } else { $extra = @('--headless') }

python "$IsaacLabDir\scripts\tools\convert_urdf.py" $urdf $out `
    --ros_package_path tiangong2pro_urdf $urdfRepo `
    --merge_joints --joint_stiffness 0 --joint_damping 0 @extra
if ($LASTEXITCODE) { throw "URDF conversion failed ($LASTEXITCODE)" }
Get-ChildItem -Recurse $out -Filter *.usd* | Select-Object FullName, Length
