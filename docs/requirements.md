# Requirements and acceptance criteria

## Business problem

A small organization needs a consistent record of employee leave requests and a manager decision. Email-only requests are hard to track and decisions are not visible in one place.

## Actors

Employee: creates a draft, corrects dates/reason, deletes an unused draft, submits a complete request, checks its status, or cancels a draft/pending request.

Manager: reviews pending requests, approves them, rejects them with a reason, and uses the report and history to review activity.

## Rules

1. Every application user has an enabled role assignment.
2. Ownership is the authenticated creator GUID; employee name/email are business data, not authorization tokens.
3. Only Draft records can be edited or deleted.
4. Submission requires employee name/email, start/end dates, reason and manager email. End date cannot precede start date.
5. Only an enabled Manager can approve or reject Pending Approval.
6. Rejection requires a nonblank comment.
7. Draft and Pending Approval may become Cancelled; terminal requests cannot be reopened in this scope.
8. Each successful state transition writes an audit entry in the same transaction.
9. History is read-only and filtered using the same ownership rule.
10. Cloud notification delivery is separate from the ERP database transaction. Flow retries must not duplicate a decision.

## State model

```mermaid
stateDiagram-v2
  [*] --> Draft
  Draft --> Pending: Submit
  Draft --> Cancelled: Cancel
  Pending --> Approved: Manager approves
  Pending --> Rejected: Manager rejects with comment
  Pending --> Cancelled: Owner or manager cancels
  Approved --> [*]
  Rejected --> [*]
  Cancelled --> [*]
```

## Out of scope

Payroll, holiday calendars, leave balances, multiple leave types, escalations to multiple managers and automatic conflict/coverage decisions. Calendar-day totals are informative only. There is no claim of production readiness or high-assurance HR decision automation.

## Course mapping

| Course requirement | Delivery |
| --- | --- |
| 3 custom ERP objects | Request table, list/card pages, workflow codeunit, plus additional objects |
| Roles and permissions | Application setup plus Employee/Manager permission sets and server-side checks |
| OData or SOAP | Custom API pages and service-enabled workflow actions |
| Business report | Filtered HTML/CSV Report object, printable to PDF |
| 4 Canvas screens | Home, My Requests, Request Form, Manager Approvals build specification; Studio construction pending |
| CRUD and role display | API operations and formulas specified; live Canvas validation pending |
| 3 Power Automate flows | Approval, decision notification, daily reminder specifications; tenant configuration pending |
| GitHub, report, defense | Versioned source, documentation, technical report and demo outline |

The assignment specifies Dynamics NAV. Business Central is being used locally; the instructor must accept that substitution.
