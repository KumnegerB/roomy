# Uses the finished Roomy.exe on made-up projects, off screen and in a real window.
$ErrorActionPreference = 'Stop'
$env:BLOOD_UI_PREFER_WARP = '1'   # The build machine has no graphics card.
$exe = (Resolve-Path Roomy.exe).Path
New-Item -ItemType Directory -Force shots | Out-Null
$shots = (Resolve-Path shots).Path
$top = 'C:\Sample\Projects'
function Make($path, $mb) {
    New-Item -ItemType Directory -Force (Split-Path "$top\$path") | Out-Null
    fsutil file createnew "$top\$path" ([long]$mb * 1000000) | Out-Null
}
Make 'film\final-cut.mov' 273; Make 'film\raw-01.mov' 178; Make 'film\raw-02.mov' 115
Make 'shop\package.json' 0; Make 'shop\node_modules\next\next.node' 138; Make 'shop\node_modules\three\three.js' 71
Make 'shop\node_modules\typescript\tsc.js' 58; Make 'shop\.next\cache.bin' 101; Make 'shop\public\hero.mov' 78
Make 'engine\Cargo.toml' 0; Make 'engine\target\debug\engine.exe' 220; Make 'engine\target\release\engine.exe' 94; Make 'engine\assets\world.pak' 120
Make 'lab\data\samples.csv' 147; Make 'lab\.venv\pyvenv.cfg' 0; Make 'lab\.venv\lib\torch.dll' 157
Make 'design\poster.psd' 92; Make 'backup\target\family-photos.zip' 94

function Run([string[]]$steps) {
    $p = Start-Process $exe -ArgumentList (@('--script') + $steps) -PassThru -WorkingDirectory $shots
    if (-not $p.WaitForExit(90000)) { $p.Kill(); throw "Still running: $steps" }
    if ($p.ExitCode -ne 0) { throw "Exit $($p.ExitCode): $steps" }
}
Run @($top, 'rest', 'rings.png', 'click:379,27', 'rest', 'blocks.png', 'click:519,27', 'rest', 'city.png', 'hover:420,330', 'rest', 'hover.png')
Run @('start', 'rest', 'start.png')
Run @('memory', 'wait:2500', 'click:379,27', 'wait:1500', 'memory.png')

# Tick two folders, review them, and move them to the Recycle Bin.
Run @($top, 'rest', 'click:1030,150', 'rest', 'clean.png', 'click:1030,395', 'click:1030,439', 'rest', 'click:1030,716', 'rest', 'review.png', 'click:1030,342', 'rest', 'wait:2500', 'moved.png')
$bin = @((New-Object -ComObject Shell.Application).Namespace(10).Items() | ForEach-Object { $_.Name })
Write-Host "In the Recycle Bin: $($bin -join ', ')"
if (Test-Path "$top\engine\target") { throw 'engine\target was not moved' }
if (Test-Path "$top\shop\node_modules") { throw 'shop\node_modules was not moved' }
if ('target' -notin $bin -or 'node_modules' -notin $bin) { throw 'They are gone, but not in the Recycle Bin' }
if (-not (Test-Path "$top\backup\target\family-photos.zip")) { throw 'It touched a folder that is not a build' }
if (-not (Test-Path "$top\shop\public\hero.mov")) { throw 'It touched a file that is not a build' }

# A real window: does it open, stay open, and rest?
$p = Start-Process $exe -ArgumentList $top -PassThru
Start-Sleep 8
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$area = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$map = New-Object System.Drawing.Bitmap $area.Width, $area.Height
[System.Drawing.Graphics]::FromImage($map).CopyFromScreen($area.Location, [System.Drawing.Point]::Empty, $area.Size)
$map.Save("$shots\window.png")
$p.Refresh()
if ($p.HasExited) { throw "The window closed by itself with exit $($p.ExitCode)" }
$one = $p.TotalProcessorTime; Start-Sleep 5; $p.Refresh()
Write-Host ("Window: '{0}', {1:n0} MB, {2:n1}% of one core while idle" -f $p.MainWindowTitle, ($p.WorkingSet64 / 1MB), (($p.TotalProcessorTime - $one).TotalSeconds / 5 * 100))
[void]$p.CloseMainWindow()
if (-not $p.WaitForExit(10000)) { $p.Kill(); throw 'It did not close when asked' }
Write-Host "Closed with exit $($p.ExitCode)"
