# Leave Request Management

Individual ERP project by **Yassine Mathlouthi**. Employees submit leave requests; managers approve or reject them. The ERP is a local Business Central sandbox, the successor to Dynamics NAV. Course acceptance of Business Central in place of NAV must be confirmed with the instructor.

## Current delivery status

| Component | Status |
| --- | --- |
| ERP request screens, ownership, role checks | Implemented; earlier version published and employee isolation verified |
| Cancellation, decision comments, timestamps, workflow history | Implemented and compiled; latest runtime verification pending |
| Request, event and current-identity APIs | All 24 two-account API acceptance checks passed |
| Filtered printable HTML / CSV report | Implemented and compiled; runtime download check pending |
| AL workflow test app | All 12 isolated tests passed in the sandbox after the harness correction |
| PowerShell build, publish and API acceptance scripts | Implemented; build verified, deployment/API execution pending |
| Power Apps | Maker access verified; blank Studio app started, no completed saved app export yet |
| Custom connector | OpenAPI definition prepared; gateway/connection/import validation pending |
| Power Automate | Three flow build specifications prepared; no deployed flow exports yet |

No cloud app, flow or test run is presented as completed merely because its specification or source compiles.

## Scope

- One leave type, two application roles: Employee and Manager.
- States: Draft, Pending Approval, Approved, Rejected, Cancelled.
- Employees can access their own requests, edit/delete drafts, submit them and cancel drafts or pending requests.
- Managers can view all requests and decide pending ones. Rejection requires a comment.
- Calendar-day counts include weekends. Payroll, holiday calendars and leave balances are excluded.
- Only synthetic test data is used. No email is sent by AL code; cloud flows must be configured and tested separately.

## Architecture

```mermaid
flowchart LR
  Employee[Employee Canvas app connection] --> Gateway[On-premises data gateway]
  Manager[Manager Canvas app connection] --> Gateway
  Gateway --> API[Business Central role-aware API]
  API --> Requests[(Leave requests)]
  API --> Events[(Workflow audit entries)]
  Flows[Power Automate flows] --> Gateway
  Flows --> Approval[Human approval and notifications]
```

Cloud Power Apps cannot resolve `bcdev` directly. The gateway and per-user Business Central connections are required. A shared administrator connection must not be used for employee CRUD. The local HTTP endpoint is for this demo machine, not for public exposure.

## Start here

1. [Installation and one-pass local test procedure](docs/installation.md)
2. [Employee and manager user guide](docs/user-guide.md)
3. [Roles and access rules](docs/roles.md)
4. [API reference](docs/api.md)
5. [Power Apps build guide](powerapps/README.md)
6. [Power Automate build guide](powerautomate/README.md)
7. [Acceptance matrix and evidence](docs/testing.md)

## Repository

| Folder | Contents |
| --- | --- |
| `nav` | AL extension, including permission sets, APIs and report |
| `tests/al` | Separate isolated AL test app and runner |
| `scripts` | Build, local publish, connection discovery and API checks |
| `docs` | Requirements, architecture, guides and test plan |
| `powerapps` | Connector contract and four-screen implementation guide |
| `powerautomate` | Three flow specifications and error-handling requirements |
| `rapport` | Technical report source |
| `presentation` | Defense outline and demonstration script |

Generated `.app` packages, downloaded symbols, local editor settings, credentials, certificates, logs and test output are ignored. Build outputs appear in `artifacts` and are never committed. Never put passwords, tokens, recovery keys or real personal information in the repository.

## Demo environment

- Container: `bcdev`; company: `CRONUS FR`; tenant: `default`.
- Browser: `http://bcdev/BC/?tenant=default&page=50101`.
- Users: `ADMIN` (Manager) and `EMPLOYEE` (Employee); passwords are set privately.
- Employee BC permission sets: `D365 BASIC` and `LEAVE EMPLOYEE`.
- Application roles must also be enabled on **Leave User Setup**.
- Keep the existing app ID/name/publisher in `nav/app.json` to preserve the installed extension identity during the current demo.

## Validation

The extension and separate test application compile with AL 18.1 against Business Central 29.2 symbols. Earlier screenshots verify draft creation, submission, approval/rejection, and employee list isolation. The latest isolated AL workflow suite passed all 12 functions. All 24 two-account API checks passed on 2026-12-14. Report-download and cloud runtime checks remain pending. Do not mark acceptance cases passed until that evidence exists.

## References

- [Microsoft: container development environment](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-get-started-container-sandbox)
- [Microsoft: AL development overview](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dev-overview)
- [Microsoft: publishing APIs and web services](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/webservices/publish-web-service)
- [Microsoft: OData actions](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-creating-and-interacting-with-odatav4-bound-action)
- [Microsoft: custom connectors](https://learn.microsoft.com/en-us/connectors/custom-connectors/)
- [Microsoft: Canvas app source limitations](https://learn.microsoft.com/en-us/power-apps/maker/canvas-apps/power-apps-yaml)
