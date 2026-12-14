# Consolidated acceptance tests

## Evidence status

Verified so far: extension compilation; draft creation; submission; approval and rejection; separate employee login; employee isolation after role checks. The current extension and separate AL test app compile with no warnings. New lifecycle, API, report and cloud acceptance cases below have not yet been executed.

The corrected isolated AL test runner passed all 12 functions after both apps were published. This is runtime evidence for the AL workflow suite; the subsequent two-account HTTP API suite passed all 24 checks on 2026-12-14. Report-download and cloud cases remain pending. Run the remaining procedures in [installation](installation.md).

| ID | Actor | Scenario | Expected result | Latest status |
| --- | --- | --- | --- | --- |
| ERP-01 | Employee | Create/edit/delete own draft | CRUD works; other users' records remain hidden | Latest version pending |
| ERP-02 | Employee | Submit incomplete request | Required field error; status remains Draft | Pending |
| ERP-03 | Employee | End before start | Validation error | Pending |
| ERP-04 | Employee | Submit complete request | Pending, timestamp and one history event | Earlier submission verified; new history pending |
| ERP-05 | Employee | Approve/reject own pending request via API | Server denies operation | Pending |
| ERP-06 | Manager | Approve pending request | Approved, actor/comment/time saved | Earlier decision verified; new metadata pending |
| ERP-07 | Manager | Reject without comment | Rejected action blocked | Pending |
| ERP-08 | Manager | Reject with reason | Rejected with reason and history event | Earlier rejection verified; new comment pending |
| ERP-09 | Employee | Cancel draft/pending request | Cancelled; terminal record retained | Pending |
| ERP-10 | Either | Change a terminal record or decide twice | Blocked | Pending |
| ERP-11 | Employee | Open another owner's copied card/API link | No data disclosed | Pending |
| ERP-12 | Either | Edit/delete an audit entry | Blocked | Pending |
| ERP-13 | Disabled user | Open request list | Access denied | Pending |
| ERP-14 | Either | Download HTML/CSV report | Correct filtered rows and calendar-day totals | Pending |
| API-01 | Two accounts | Run Test-LeaveApi.ps1 | All checks pass, credentials never saved | Passed 24/24 on 2026-12-14 |
| API-02 | Employee | PATCH with stale ETag | Conflict/precondition failure; no overwrite | Pending manual check |
| APP-01 | Employee | Four-screen CRUD and submit in Canvas | Same rules as ERP | Requires gateway and actual Canvas app |
| APP-02 | Manager | Approvals screen | Only manager sees action controls; server still enforces role | Requires Canvas app |
| FLOW-01 | Manager | Approval flow and replay same event | One active approval; valid decision reflected in ERP | Requires configured flow |
| FLOW-02 | Employee | Decision notification | Correct request/status/comment, no extra recipients | Requires configured flow |
| FLOW-03 | Manager | Age pending request/reminder | Daily reminder deduplicated by request/date | Requires configured flow |
| FLOW-04 | Maker | Connector/gateway failure | Catch scope logs failure and notifies configured owner | Requires configured flow |

## First sandbox run and harness correction

Both the main extension and the test app published successfully. The first run exposed an expected-error fixture rollback in `EmployeeCannotApproveOwnRequest`. The runner also counted the codeunit aggregate callback as a second test and displayed a stale expected-error message.

The corrected tests use AutoCommit only where a fixture must survive AssertError, while requiring Function isolation so the whole test is still rolled back at completion. The runner counts actual test functions, clears expected errors and refuses a success result unless all 12 functions executed. The revised extension/test packages compile. The subsequent sandbox rerun completed without failures. The runner also checked that all 12 test functions executed.
## First two-account API run

The API run passed company discovery, both backend identity checks, employee draft creation/editing, date validation, denial of read/edit/delete against a manager-owned request, and employee list isolation. It then failed on the employee Submit bound action with an indirect TableData read-permission error.

The API action handlers and checked table workflow method now declare narrowly scoped permissions for their own request table. The employee permission set remains indirect. The update compiles, but the subsequent rerun passed all 24 API checks on 2026-12-14.
## Recording results

Capture the request reference, actor, expected result, actual result, date and a screenshot or test log. Redact passwords, web-service keys and account identifiers from evidence. Do not commit generated logs containing private environment details. Add selected redacted evidence to docs only after review.

Unit tests use Function isolation in a separate app; API tests deliberately keep their synthetic decided records as evidence. Keep notification flows disabled during automated tests and use controlled mailboxes for deliberate cloud tests.

## Verified API run - 2026-12-14

Both apps published, all 12 isolated AL tests completed, and the local API results contain 24 checks with no failures. Credentials and raw environment logs are not committed. Report download and cloud integration still need separate verification.

- Passed: Company discovered.
- Passed: Employee backend identity.
- Passed: Manager backend identity.
- Passed: Employee creates draft.
- Passed: Employee edits own draft.
- Passed: Invalid dates are rejected.
- Passed: Employee cannot read manager request.
- Passed: Employee cannot edit manager request.
- Passed: Employee cannot delete manager request.
- Passed: Employee list has only own records.
- Passed: Submission records status and timestamp.
- Passed: Employee approval denied.
- Passed: Employee rejection denied.
- Passed: Pending request is locked.
- Passed: Rejection requires reason.
- Passed: Manager approval is visible to employee.
- Passed: Second decision blocked.
- Passed: Approved request cannot be cancelled.
- Passed: Manager rejection with reason.
- Passed: Employee cancellation.
- Passed: Draft deletion.
- Passed: Submission and approval have immutable event records.
- Passed: No duplicate approval event.
- Passed: Event deletion is forbidden.
