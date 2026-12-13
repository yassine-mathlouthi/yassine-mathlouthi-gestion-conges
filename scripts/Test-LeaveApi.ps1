# Integration tests for the local demo only. Creates synthetic requests and keeps their history.
[CmdletBinding()]
param(
    [pscredential]$EmployeeCredential,
    [pscredential]$ManagerCredential,
    [string]$CompanyName = 'CRONUS FR'
)
$ErrorActionPreference = 'Stop'
if (-not $EmployeeCredential) { $EmployeeCredential = Get-Credential -UserName EMPLOYEE -Message 'Employee demo credentials' }
if (-not $ManagerCredential) { $ManagerCredential = Get-Credential -UserName ADMIN -Message 'Manager demo credentials' }
$apiBase = 'http://bcdev:7048/BC/api/yassinemathlouthi/leaveManagement/v1.0'
$results = New-Object Collections.Generic.List[object]
$employeeHeaders = @{}
$managerHeaders = @{}

function New-Headers([pscredential]$Credential) {
    $pair = $Credential.UserName + ':' + $Credential.GetNetworkCredential().Password
    return @{Authorization = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($pair)); Accept = 'application/json'}
}

function Invoke-Api([hashtable]$Headers, [string]$Method, [string]$Relative, $Body = $null, [string]$ETag = '') {
    $uri = $apiBase + $Relative
    if ($uri.Contains('?')) { $uri += '&tenant=default' } else { $uri += '?tenant=default' }
    $requestHeaders = $Headers.Clone()
    if ($ETag) { $requestHeaders['If-Match'] = $ETag }
    $arguments = @{Uri=$uri; Method=$Method; Headers=$requestHeaders; ErrorAction='Stop'}
    if ($null -ne $Body) { $arguments['Body']=$Body | ConvertTo-Json -Depth 8 -Compress; $arguments['ContentType']='application/json' }
    try { return Invoke-RestMethod @arguments } finally { $requestHeaders.Clear() }
}

function Assert-True([bool]$Condition, [string]$Name) {
    $results.Add([pscustomobject]@{test=$Name; passed=$Condition})
    if (-not $Condition) { throw "FAIL: $Name" }
    Write-Host "PASS: $Name"
}

function Assert-Blocked([scriptblock]$Action, [string]$Name, [string]$ExpectedMessage = '', [int[]]$AllowedStatusCodes = @(400,403,404)) {
    $blocked = $false
    try { & $Action | Out-Null }
    catch {
        $response = $_.Exception.Response
        $status = if ($response) { [int]$response.StatusCode } else { 0 }
        $detail = $_.ErrorDetails.Message
        if (-not $detail -and $response -and $response.PSObject.Methods['GetResponseStream']) {
            $reader = New-Object IO.StreamReader($response.GetResponseStream())
            try { $detail = $reader.ReadToEnd() } finally { $reader.Dispose() }
        }
        if ($status -in $AllowedStatusCodes) {
            $blocked = (-not $ExpectedMessage) -or ($detail -match $ExpectedMessage)
        }
    }
    Assert-True $blocked $Name
}

function New-Draft([hashtable]$Headers, [string]$Name) {
    return Invoke-Api $Headers POST ($script:companyPath+'/leaveRequests') @{
        employeeName=$Name; employeeEmail='employee@example.invalid'; managerEmail='manager@example.invalid';
        startDate='2027-01-10'; endDate='2027-01-12'; reason='Synthetic integration test'
    }
}

try {
    $employeeHeaders = New-Headers $EmployeeCredential
    $managerHeaders = New-Headers $ManagerCredential
    $companies = Invoke-Api $managerHeaders GET '/companies'
    $company = @($companies.value | Where-Object { $_.name -eq $CompanyName -or $_.displayName -eq $CompanyName })
    Assert-True ($company.Count -eq 1) 'Company discovered'
    $script:companyPath = '/companies('+$company[0].id+')'
    $employeeIdentity = Invoke-Api $employeeHeaders GET ($companyPath+'/leaveIdentities')
    $managerIdentity = Invoke-Api $managerHeaders GET ($companyPath+'/leaveIdentities')
    Assert-True (@($employeeIdentity.value).Count -eq 1 -and $employeeIdentity.value[0].role -eq 'Employee') 'Employee backend identity'
    Assert-True (@($managerIdentity.value).Count -eq 1 -and $managerIdentity.value[0].role -eq 'Manager') 'Manager backend identity'

    $draft = New-Draft $employeeHeaders 'API Test - employee approval'
    $path = $companyPath+'/leaveRequests('+$draft.id+')'
    Assert-True ($draft.status -eq 'Draft') 'Employee creates draft'
    $updated = Invoke-Api $employeeHeaders PATCH $path @{reason='Updated synthetic reason'} $draft.'@odata.etag'
    Assert-True ($updated.reason -eq 'Updated synthetic reason') 'Employee edits own draft'
    Assert-Blocked { Invoke-Api $employeeHeaders PATCH $path @{endDate='2027-01-01'} $updated.'@odata.etag' } 'Invalid dates are rejected' 'End date'

    $other = New-Draft $managerHeaders 'API Test - manager-owned'
    $otherPath = $companyPath+'/leaveRequests('+$other.id+')'
    Assert-Blocked { Invoke-Api $employeeHeaders GET $otherPath } 'Employee cannot read manager request'
    Assert-Blocked { Invoke-Api $employeeHeaders PATCH $otherPath @{reason='Forbidden change'} $other.'@odata.etag' } 'Employee cannot edit manager request'
    Assert-Blocked { Invoke-Api $employeeHeaders DELETE $otherPath $null $other.'@odata.etag' } 'Employee cannot delete manager request'
    $visible = Invoke-Api $employeeHeaders GET ($companyPath+'/leaveRequests?$top=100')
    Assert-True (@($visible.value | Where-Object {$_.ownerId -ne $draft.ownerId}).Count -eq 0) 'Employee list has only own records'

    Invoke-Api $employeeHeaders POST ($path+'/Microsoft.NAV.submit') | Out-Null
    $pending = Invoke-Api $employeeHeaders GET $path
    Assert-True ($pending.status -eq 'Pending' -and $pending.submittedAt -notlike '0001-*') 'Submission records status and timestamp'
    Assert-Blocked { Invoke-Api $employeeHeaders POST ($path+'/Microsoft.NAV.approve') @{comment='Forbidden'} } 'Employee approval denied' 'Only an enabled leave manager'
    Assert-Blocked { Invoke-Api $employeeHeaders POST ($path+'/Microsoft.NAV.reject') @{comment='Forbidden'} } 'Employee rejection denied' 'Only an enabled leave manager'
    Assert-Blocked { Invoke-Api $employeeHeaders PATCH $path @{reason='Forbidden after submission'} $pending.'@odata.etag' } 'Pending request is locked'
    Assert-Blocked { Invoke-Api $managerHeaders POST ($path+'/Microsoft.NAV.reject') @{comment=''} } 'Rejection requires reason' 'reason for rejecting'
    Invoke-Api $managerHeaders POST ($path+'/Microsoft.NAV.approve') @{comment='Approved in automated demo test'} | Out-Null
    $approved = Invoke-Api $employeeHeaders GET $path
    Assert-True ($approved.status -eq 'Approved' -and $approved.decidedBy -and $approved.decisionComment -eq 'Approved in automated demo test') 'Manager approval is visible to employee'
    Assert-Blocked { Invoke-Api $managerHeaders POST ($path+'/Microsoft.NAV.reject') @{comment='Second decision'} } 'Second decision blocked'
    Assert-Blocked { Invoke-Api $employeeHeaders POST ($path+'/Microsoft.NAV.cancel') } 'Approved request cannot be cancelled'

    $rejectionDraft = New-Draft $employeeHeaders 'API Test - rejection'
    $rejectionPath = $companyPath+'/leaveRequests('+$rejectionDraft.id+')'
    Invoke-Api $employeeHeaders POST ($rejectionPath+'/Microsoft.NAV.submit') | Out-Null
    Invoke-Api $managerHeaders POST ($rejectionPath+'/Microsoft.NAV.reject') @{comment='Coverage needed for requested dates'} | Out-Null
    $rejected = Invoke-Api $employeeHeaders GET $rejectionPath
    Assert-True ($rejected.status -eq 'Rejected' -and $rejected.decisionComment) 'Manager rejection with reason'

    $cancelDraft = New-Draft $employeeHeaders 'API Test - cancellation'
    $cancelPath = $companyPath+'/leaveRequests('+$cancelDraft.id+')'
    Invoke-Api $employeeHeaders POST ($cancelPath+'/Microsoft.NAV.submit') | Out-Null
    Invoke-Api $employeeHeaders POST ($cancelPath+'/Microsoft.NAV.cancel') | Out-Null
    $cancelled = Invoke-Api $employeeHeaders GET $cancelPath
    Assert-True ($cancelled.status -eq 'Cancelled') 'Employee cancellation'

    $deleteDraft = New-Draft $employeeHeaders 'API Test - disposable draft'
    $deletePath = $companyPath+'/leaveRequests('+$deleteDraft.id+')'
    Invoke-Api $employeeHeaders DELETE $deletePath $null $deleteDraft.'@odata.etag' | Out-Null
    Assert-Blocked { Invoke-Api $employeeHeaders GET $deletePath } 'Draft deletion'

    $filter = [Uri]::EscapeDataString('requestId eq '+$draft.id)
    $events = Invoke-Api $employeeHeaders GET ($companyPath+'/leaveEvents?$filter='+$filter)
    Assert-True (@($events.value).Count -eq 2) 'Submission and approval have immutable event records'
    Assert-True (@($events.value | Where-Object {$_.newStatus -eq 'Approved'}).Count -eq 1) 'No duplicate approval event'
    $eventPath = $companyPath+'/leaveEvents('+$events.value[0].id+')'
    Assert-Blocked { Invoke-Api $managerHeaders DELETE $eventPath $null '*' } 'Event deletion is forbidden' '' @(400,403,404,405)
    Write-Host 'API acceptance checks completed. Synthetic decided requests were retained as audit evidence.'
} finally {
    $outputRoot = Join-Path (Split-Path -Parent $PSScriptRoot) 'artifacts/test-results'
    New-Item -ItemType Directory -Path $outputRoot -Force | Out-Null
    ConvertTo-Json -InputObject $results.ToArray() -Depth 4 | Set-Content -LiteralPath (Join-Path $outputRoot 'api-results.json') -Encoding UTF8
    $employeeHeaders.Clear(); $managerHeaders.Clear()
    $EmployeeCredential=$null; $ManagerCredential=$null
}

