# Run in Windows PowerShell 5.1 as administrator. Local demo container only.
[CmdletBinding()]
param([string]$ContainerName = 'bcdev', [switch]$RunUnitTests, [string]$CompanyName = 'CRONUS FR', [pscredential]$Credential)
$ErrorActionPreference = 'Stop'
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Open Windows PowerShell as administrator before running this script.'
}
if ($PSVersionTable.PSVersion.Major -ne 5) { throw 'Use Windows PowerShell 5.1 for Business Central management commands.' }
Import-Module BcContainerHelper -ErrorAction Stop
& (Join-Path $PSScriptRoot 'Build.ps1') -IncludeTests:$RunUnitTests
$projectRoot = Split-Path -Parent $PSScriptRoot
$appFile = Join-Path $projectRoot 'artifacts/leave-management.app'
# Use the same development endpoint as VS Code. Keep the credentials in memory only.
if (-not $Credential) { $Credential = Get-Credential -UserName ADMIN -Message 'Local Business Central administrator' }
Publish-BcContainerApp -containerName $ContainerName -appFile $appFile -tenant default -useDevEndpoint -credential $Credential -sync -syncMode Add
if ($RunUnitTests) {
    $testFile = Join-Path $projectRoot 'artifacts/leave-management-tests.app'
    Publish-BcContainerApp -containerName $ContainerName -appFile $testFile -tenant default -useDevEndpoint -credential $Credential -sync -syncMode Add
    Invoke-NavContainerCodeunit -containerName $ContainerName -tenant default -CompanyName $CompanyName -CodeunitId 50141
    Write-Host 'The isolated AL test runner completed without reporting failures.'
}
Write-Host 'Published. Refresh both browser sessions. No email flows were enabled.'
