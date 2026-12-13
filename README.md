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
The extension includes request data, list/card pages, validated submission, and approval/rejection. Enabled role assignments control access. Employees see their own requests; managers see all requests and can decide pending requests. Ownership and workflow checks also run on the server. The employee permission set uses indirect request data permissions. See [roles and acceptance checks](docs/roles.md) for configuration, limits and pending runtime tests. Power Apps, Power Automate, the API and the report remain planned work.

## Validation
The table and pages compiled and were published. Draft creation, submission, approval and rejection were verified in the sandbox. Manager and employee logins and role assignments were configured. The new ownership and manager checks compile; the two-account runtime acceptance checks still need to be run after publishing.

## References
- Microsoft Business Central container setup: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-get-started-container-sandbox
- Microsoft AL development documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dev-overview
