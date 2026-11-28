param([string]$GamePath)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$lib = Join-Path $root 'lib'
$projects = Get-ChildItem $root -Filter *.csproj -Recurse | Where-Object { $_.FullName -notmatch '[\\/](obj|bin|release)[\\/]' }
$required = @($projects | ForEach-Object { ([xml](Get-Content $_.FullName -Raw)).Project.ItemGroup.Reference | ForEach-Object { $_.Include } } | Where-Object { $_ -and $_ -notmatch '^System(\.|$)' } | Sort-Object -Unique | ForEach-Object { "$_.dll" })
function Complete($dir) { if (!(Test-Path $dir)) { return $false }; foreach($dll in $required) { if (!(Test-Path (Join-Path $dir $dll))) { return $false } }; return $true }
if (Complete $lib) { Write-Host 'Using existing lib references'; exit 0 }
$paths = @($GamePath, $env:MONSTERPATCH_GAME_DIR, $env:MONSTERPATCH_LIB_DIR, $root, (Split-Path $root)) | Where-Object { $_ }
$steam = @((Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath, "${env:ProgramFiles(x86)}\Steam") | Where-Object { $_ -and (Test-Path $_) } | Select-Object -Unique
foreach($s in $steam) {
  $libraries = @($s)
  $vdf = Join-Path $s 'steamapps\libraryfolders.vdf'
  if(Test-Path $vdf) { $libraries += @(Select-String -Path $vdf -Pattern '"path"\s+"([^"]+)"' | ForEach-Object { $_.Matches[0].Groups[1].Value.Replace('\\','\') }) }
  foreach($l in $libraries) { $common=Join-Path $l 'steamapps\common'; if(Test-Path $common) { $paths += @(Get-ChildItem $common -Directory | Where-Object Name -like '*monsterpatch*' | ForEach-Object FullName) } }
}
function Import-Refs($path) {
  if(!(Test-Path $path -PathType Container)) { return }
  $dirs = @($path, (Join-Path $path 'BepInEx\core'))
  $dirs += @(Get-ChildItem $path -Directory -Filter '*_Data' -ErrorAction SilentlyContinue | ForEach-Object { Join-Path $_.FullName 'Managed' })
  New-Item -ItemType Directory -Force $lib | Out-Null
  foreach($dir in $dirs) { if(Test-Path $dir) { foreach($dll in $required) { $source=Join-Path $dir $dll; $dest=Join-Path $lib $dll; if((Test-Path $source) -and !(Test-Path $dest)) { Copy-Item $source $dest } } } }
}
foreach($p in ($paths | Select-Object -Unique)) { Import-Refs $p; if(Complete $lib) { Write-Host "References ready: $lib"; exit 0 } }
$p = Read-Host 'Enter Monsterpatch game folder (with BepInEx installed)'
if($p) { Import-Refs $p.Trim('"') }
if(!(Complete $lib)) { foreach($dll in $required) { if(!(Test-Path (Join-Path $lib $dll))) { Write-Host "Missing: $dll" } }; exit 1 }
exit 0
