# Leave Request Management

Student ERP project: employees submit leave requests and managers approve or reject them.

## Scope
- One leave type; two roles: Employee and Manager.
- Status: Draft, Pending Approval, Approved, Rejected, Cancelled.
- Fields: request number, employee, start date, end date, reason, status, manager, decision comment.
- Planned: employees access their own requests, and managers approve or reject them. Role enforcement and cancellation are not implemented yet.
- Validate that the end date is not before the start date.
- No payroll, leave balances, public-holiday calculations, or real personal data.

## Planned deliverables
- ERP: request table, list/card pages, approval codeunit, permission sets, API/web service, and leave request report.
- Power Apps: Home, My Requests, Request Form, Manager Approvals.
- Power Automate: approval flow, decision notification flow, scheduled pending-request reminder.

## Environment
Local Business Central Docker sandbox: bcdev; demo company: CRONUS FR.
Web client: http://bcdev/BC/?tenant=default
Credentials must never be committed to this repository.
The assignment names Dynamics NAV; confirm with the instructor that Business Central with AL extensions is accepted.
Power Apps and Power Automate access and local ERP connectivity still need to be verified.

## Folders
- docs: requirements, diagrams, technical and user guides
- nav: AL extension source, configuration, and installation scripts
- powerapps: exported app and screenshots
- powerautomate: exported flows and descriptions
- rapport: final report
- presentation: slides and demo outline

## Progress
- [x] Local Business Central sandbox created and login verified
- [x] Project scope and folders created
- [ ] Verify course acceptance and Power Platform access
- [x] Configure AL development tools
- [x] Build and publish the request table, status enum, list and card pages
- [x] Verify successful submission to Pending Approval in the sandbox
- [ ] Add approval decisions, role enforcement, API and report
- [ ] Build Power Apps and flows
- [ ] Document and demonstrate the complete process

## Local development
1. Run a Windows-container Business Central sandbox named `bcdev`.
2. Install Visual Studio Code and the AL Language extension matching the sandbox.
3. Open `nav` and run **AL: Go!** only if creating a new project; this repository already includes `app.json`.
4. Create an untracked `nav/.vscode/launch.json` with an AL `launch` configuration: environmentType `OnPrem`, server `http://bcdev`, serverInstance `BC`, authentication `UserPassword`, tenant `default`, startupObjectType `Page`, startupObjectId `50101`.
5. Run **AL: Download Symbols**, then **AL: Package** and **Run Without Debugging**.
6. Enter local demo credentials only when VS Code requests them.

## Current implementation
The extension includes the request table, status enum, list and card pages, and a submission codeunit. Submission checks required fields and dates before changing a draft to Pending Approval. Submitted requests cannot be edited through the card or deleted through normal table operations. Approve and Reject actions are available for pending requests, with confirmation and a server-side status check. Manager-only authorization is not implemented yet; these actions are currently for administrator-led sandbox testing. It does not send email or enforce per-user access yet. Role setup and assignable Employee/Manager permission sets are available; see [role setup](docs/roles.md). Workflow role enforcement and employee record isolation are the next step. Power Apps, Power Automate, the API and the report remain planned work.

## Validation
The initial table, enum and pages compiled and were published successfully. Two demo requests were created through the web client. Submission, approval and rejection were subsequently verified in the web client. Role setup and permission sets compile; sandbox configuration is pending.

## References
- Microsoft Business Central container setup: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-get-started-container-sandbox
- Microsoft AL development documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dev-overview
