[CmdletBinding()]
param([pscredential]$Credential, [string]$CompanyName='CRONUS FR')
$ErrorActionPreference='Stop'
if (-not $Credential) { $Credential=Get-Credential -Message 'Enter a local Business Central demo user' }
$pair=$Credential.UserName+':'+$Credential.GetNetworkCredential().Password
$headers=@{Authorization='Basic '+[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($pair));Accept='application/json'}
$pair=$null
try {
    $base='http://bcdev:7048/BC/api/yassinemathlouthi/leaveManagement/v1.0'
    $companies=Invoke-RestMethod -Uri ($base+'/companies?tenant=default') -Headers $headers
    $company=@($companies.value | Where-Object { $_.name -eq $CompanyName -or $_.displayName -eq $CompanyName })
    if($company.Count -ne 1){throw 'Could not identify exactly one company. Check CompanyName.'}
    [pscustomobject]@{CompanyId=$company[0].id;ApiBase=$base;Tenant='default';User=$Credential.UserName}
} finally { $headers.Clear();$Credential=$null }
