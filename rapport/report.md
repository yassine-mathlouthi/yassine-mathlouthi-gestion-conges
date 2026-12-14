# Leave Request Management

**Author:** Yassine Mathlouthi  
**Module:** ERP project  
**Status:** Technical report draft; cloud deployment and latest runtime evidence pending

## 1. Context and objective

The project manages employee leave requests through a complete draft, submission, manager-decision and tracking process. It uses a local Microsoft Dynamics 365 Business Central sandbox as the ERP. The assignment names Dynamics NAV, so instructor approval of this successor platform remains an explicit prerequisite.

## 2. Scope and actors

The employee manages their own drafts, submits complete requests and can cancel a draft or pending request. A manager reviews pending requests and approves or rejects with a decision comment. The scope deliberately excludes payroll, leave balances, holiday calendars and multiple leave types. Calendar-day duration is informative only.

## 3. ERP implementation

The extension contains a request table, a status enum, employee/manager role setup, request list and card pages, a workflow codeunit, an access codeunit, immutable transition history, custom APIs and a report object. Required fields and date ordering are checked before submission. Rejection needs a reason. Status changes re-read and lock the request, validate role/ownership/current state and insert a history entry in the same transaction.

Business Central system creator GUIDs determine ownership. Employee names and email addresses do not authorize access. Employee data permissions are indirect; checked pages, APIs, report and codeunits supply the object permissions needed for their operations. Managers can view all records. The administrator's SUPER permission is retained for sandbox administration, so employee security is demonstrated using a separate account without SUPER.

## 4. Integration design

The custom REST API exposes draft CRUD, current user identity, workflow actions and audit events. It uses GUID record keys, ETags for update/delete concurrency and explicit server-side filters. Cloud Power Apps requires an on-premises gateway to reach the private local sandbox. Each Canvas user must use a BC-backed connection representing that user; a shared administrator connection would invalidate employee isolation.

The planned four Canvas screens are Home, My Requests, Request Form and Manager Approvals. The repository includes a connector contract and formula/property reference. A completed exported Canvas app has not yet been produced.

The three Power Automate specifications cover human approval, decision notification and scheduled reminders. A durable unique event ledger is required for deduplication. Try/Catch scopes, run-after failure handling, bounded retries and re-reading state avoid silent failures or stale approvals. Deployed flow exports and cloud runtime evidence remain pending.

## 5. Report and traceability

The filtered Report object downloads either printable HTML or CSV. It includes request, employee, dates, calendar days, status and decision comment. The report uses the caller's access filters. HTML escapes user data, and CSV values are quoted with formula-prefix protection. HTML can be printed to PDF through a browser. Workflow history records status transitions, actor, time and decision comment; it does not invent events for records created before audit logging existed.

## 6. Testing and results

The extension and separate test application compile successfully. Earlier web-client checks verified draft creation, submission, manager approval/rejection and employee isolation. Twelve AL tests cover workflow validations and state protection. A two-account API script covers CRUD, ownership, forbidden decisions, cancellation and audit events. The isolated AL suite passed all 12 tests, and the two-account API suite passed all 24 checks on 2026-12-14. Report-download and cloud runtime verification remain pending. The acceptance matrix records pending cases explicitly.

## 7. Project management

The personal GitHub repository stores focused commits, source, guides, scripts and integration specifications. Secrets, local editor state, build outputs, symbols and logs are ignored. A future transfer to the course organization preserves repository history. A Kanban board, issues, exported cloud artifacts, final evidence and the 5-8 minute demonstration video remain to be completed when course access and runtime verification are ready.

## 8. Limits and next verification

This is a student sandbox, not a production HR system. Real personal data is not used. The local HTTP service is not exposed publicly. The gateway, connector connections and cloud flows need tenant-specific configuration and deliberate email testing. The latest API/report/lifecycle features need end-to-end verification before the report can be marked final.

## References

See the repository README and API reference for Microsoft documentation on AL development, container sandboxes, OData actions, custom connectors and Canvas source limitations.
