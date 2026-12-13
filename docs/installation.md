# Installation and local verification

## Existing environment

Windows containers and Hyper-V are enabled. The `bcdev` sandbox is already running, the AL extension is installed, and symbols are downloaded. Do not recreate the container or remove the extension merely to publish these changes.

## Build without publishing

From the repository root in PowerShell:

```powershell
.\scripts\Build.ps1 -IncludeTests
```

The script uses the matching VS Code AL compiler and the .NET 10 runtime installed for VS Code. It writes `artifacts/leave-management.app` and `artifacts/leave-management-tests.app`. The test app is separate from the production extension. A successful build is not a passing test run.

## Publish and run the 12 isolated workflow tests

Open **Windows PowerShell 5.1 as administrator**, navigate to this repository, then run:

```powershell
.\scripts\Publish-Local.ps1 -RunUnitTests
```

This builds both apps, prompts privately for the local ADMIN credentials, publishes through the same development endpoint as VS Code with additive schema synchronization, and invokes test runner 50141 in `CRONUS FR`. The runner uses Function test isolation so the synthetic records and role changes in each unit test roll back. BcContainerHelper may create a temporary Windows-authenticated user inside the container to invoke the codeunit; its helper disables that user afterwards. This does not create a Windows account on the host.

The unsigned packages are locally built student development packages. The script does not use Clean or ForceSync. Read the output and stop on any error; do not claim success unless the test runner completes. Keep all deployed cloud notification flows off while running test suites.

If Windows refuses a local script, run the individual reviewed commands rather than changing machine-wide execution policy. If publishing reports a development/global scope conflict, use VS Code **Run Without Debugging** to publish the main extension, and retain the full error before changing scope. Do not uninstall an extension or delete data as a workaround.

## Run the two-account API tests

After publishing:

```powershell
.\scripts\Test-LeaveApi.ps1
```

Enter the EMPLOYEE and ADMIN passwords into the private credential dialogs. The script never stores passwords. It tests identity, ownership, draft CRUD, invalid dates, decisions, comments, cancellation and audit events. Synthetic decided requests are retained as audit evidence. Only a disposable draft created by that test run is deleted. Results are saved to ignored `artifacts/test-results/api-results.json`.

Bound-action names and enum values must be confirmed against the live API metadata. If one fails, preserve the HTTP error and do not weaken the authorization checks to make a test pass.

## Browser verification

Refresh the normal ADMIN session and the EMPLOYEE InPrivate session. A report is available through the **Leave Requests Report** action or Tell Me search. Choose HTML for a printable report or CSV for data export. Print the HTML to PDF from the browser if required.

## Cloud prerequisites

Maker access to Power Apps has been verified. Cloud integration additionally needs an on-premises data gateway installed and signed in with the school/work account, compatible licensing for custom connectors/gateway usage, per-user BC connections, and an authorized mailbox for the demo approvals. Localhost/private DNS URLs cannot be reached directly by a cloud flow. Gateway credentials/recovery keys and account sign-in must remain private.
