[CmdletBinding()]
param([switch]$IncludeTests)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$navRoot = Join-Path $projectRoot 'nav'
$artifactRoot = Join-Path $projectRoot 'artifacts'
$symbols = Join-Path $navRoot '.alpackages'
if (-not (Test-Path -LiteralPath $symbols)) { throw 'Download AL symbols in VS Code before building.' }
$extension = Get-ChildItem -LiteralPath (Join-Path $env:USERPROFILE '.vscode/extensions') -Directory |
    Where-Object Name -Like 'ms-dynamics-smb.al-*' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $extension) { throw 'Install the AL Language extension matching the sandbox.' }
$compiler = Join-Path $extension.FullName 'bin/alc.dll'
$runtimeRoot = Join-Path $env:APPDATA 'Code/User/globalStorage/ms-dotnettools.vscode-dotnet-runtime/.dotnet'
$runtime = Get-ChildItem -LiteralPath $runtimeRoot -Directory -ErrorAction SilentlyContinue |
    Where-Object Name -Like '10.*' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if ($runtime) { $dotnet = Join-Path $runtime.FullName 'dotnet.exe' }
else { $dotnet = (Get-Command dotnet -ErrorAction Stop).Source }
New-Item -ItemType Directory -Path $artifactRoot -Force | Out-Null
$package = Join-Path $artifactRoot 'leave-management.app'
& $dotnet $compiler "/project:$navRoot" "/packagecachepath:$symbols" "/out:$package"
if ($LASTEXITCODE -ne 0) { throw 'Extension compilation failed.' }
if ($IncludeTests) {
    $testSymbols = Join-Path $artifactRoot 'test-symbols'
    New-Item -ItemType Directory -Path $testSymbols -Force | Out-Null
    Get-ChildItem -LiteralPath $symbols -Filter '*.app' | Copy-Item -Destination $testSymbols -Force
    Copy-Item -LiteralPath $package -Destination (Join-Path $testSymbols 'leave-management.app') -Force
    $testProject = Join-Path $projectRoot 'tests/al'
    $testPackage = Join-Path $artifactRoot 'leave-management-tests.app'
    & $dotnet $compiler "/project:$testProject" "/packagecachepath:$testSymbols" "/out:$testPackage"
    if ($LASTEXITCODE -ne 0) { throw 'Test application compilation failed.' }
}
Write-Host "Build completed: $package"
