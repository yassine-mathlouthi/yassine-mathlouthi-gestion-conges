# Architecture and design decisions

Business Central is the source of truth. Request pages and APIs call the same workflow methods; the client cannot set status fields directly. A single locked reread protects each state transition from two simultaneous decisions. The audit insertion occurs in the same transaction as the status change.

## Data model

```mermaid
erDiagram
  LEAVE_USER_SETUP {
    string UserID PK
    string Role
    boolean Enabled
  }
  LEAVE_REQUEST {
    int EntryNo PK
    guid SystemId
    guid SystemCreatedBy
    string EmployeeName
    string EmployeeEmail
    date StartDate
    date EndDate
    string Reason
    string ManagerEmail
    string Status
    datetime SubmittedAt
    datetime DecidedAt
    string DecidedBy
    string DecisionComment
    datetime CancelledAt
  }
  LEAVE_REQUEST_ENTRY {
    int EntryNo PK
    guid SystemId
    guid RequestID FK
    guid OwnerID
    string PreviousStatus
    string NewStatus
    datetime PerformedAt
    string PerformedBy
    string Comment
  }
  LEAVE_REQUEST ||--o{ LEAVE_REQUEST_ENTRY : records
```

Requests use an auto-increment local reference and a system GUID for API URLs. Business Central handles system creation/modification metadata. Request indexes support owner/status and pending-age lookups. The setup table uses the BC login name to determine role; request ownership uses the account GUID so an employee name change does not transfer ownership.

## Access boundary

`LEAVE EMPLOYEE` has indirect access to request and history data. Explicit permissions are granted by the checked request pages, APIs, report and workflow objects. Managers see all requests, while employee queries add a non-user-editable page filter on creator. Card reads, mutations and workflow methods check authorization again. SUPER or permissions granted by another extension can supersede least-privilege assumptions; demo tests must use the employee account without SUPER.

Manager Email is a notification address, not proof of manager authorization. Any enabled Manager may decide pending requests in the current simple workflow. The cloud approval flow must limit delivery and accepted responses to its configured verified manager mailbox.

## Integration boundary

The custom connector describes the REST API. An on-premises gateway bridges cloud services to the private container host. Each Canvas user needs a connection tied to their own BC credentials. Cloud flow decisions use a controlled manager connection only after an authorized human approval. A shared admin CRUD connection is not used for employees.

## Delivery semantics

Database state and audit insertion are transactional. External email is not. Flow processing needs a durable event ledger, paging, bounded retries and error scopes. Retried workflow decisions are checked against the latest status. Notification delivery is at least once; an ambiguous send followed by a failed ledger update may require manual reconciliation.
