# Power Automate implementation

## Status

Supplied exports for approval, notification and reminder flows are archived in [`exports/`](exports/README.md). Their definitions have been inspected, but importing or archiving a package does not establish successful live execution. Reconnect the required connectors and verify each flow in the target environment. The specifications below describe the intended workflow; they may contain requirements not yet implemented in the exported versions.

## Shared configuration

Create a solution named **Leave Management** and environment variables for CompanyId, Tenant (`default`), VerifiedManagerEmail, ErrorMailbox, ReminderAgeHours (`48`) and ReminderTimeZone. Use the imported LeaveManagement custom connector via the gateway. Do not hardcode credentials or real addresses into repository files.

Use a controlled manager BC connection for scheduled event processing and decisions. Canvas employee CRUD continues to use each employee's own connection. Restrict who may edit the flow or change its manager connection. Human approval responses must match VerifiedManagerEmail; a request's editable Manager Email alone does not authorize an approver.

Create a durable processing ledger in Dataverse or SharePoint with a unique **EventKey** column and fields: State, RequestId, EventId, FlowName, StartedAt, CompletedAt, Attempts, ErrorSummary. Enforce unique EventKey in the data source. Configure concurrency conservatively and handle duplicate-key responses by checking the existing ledger entry. Do not use only an in-memory variable for deduplication.

## Flow 1: Leave approval

Trigger: scheduled every five minutes. Fetch all unhandled `leaveEvents` with `newStatus` Pending, paging through results.

1. For each event, create a unique ledger claim `approval:<event-id>` before starting an approval. If already processing/completed, skip it. Failed/stale entries require controlled recovery.
2. GET the current request. Skip if it is no longer Pending. Validate that the configured manager mailbox is allowed; fail visibly if configuration is missing. Do not send to arbitrary addresses from a request.
3. Start and wait for a First to respond approval assigned to VerifiedManagerEmail. Include request number, dates, reason and a link with `tenant=default`.
4. Verify responder identity matches the configured manager. Re-read the ERP record after response. If cancelled or already decided, record Skipped and do not overwrite it.
5. Call approve or reject using the manager BC connection. Include the human response comment; use a clear default reason for a rejection if the approval interface returned an empty comment.
6. Mark the ledger entry Completed only after the ERP action succeeds. A conflicting terminal-state response is reconciled with a GET, not blindly retried.

Use a Try scope and a Catch scope with run after Failed/TimedOut. Record bounded error details, request/event IDs and attempts. Notify ErrorMailbox of failures with no credentials or authorization headers. Approval timeouts leave a recoverable ledger state and the ERP request Pending; they must not auto-approve.

## Flow 2: Decision notification

Trigger: scheduled every five minutes. Fetch audit events with newStatus Approved, Rejected or Cancelled, with pagination.

For each event, claim `notify:<event-id>`. GET the associated request, compose a notification to its controlled demo employee address, include status, dates, decision comment and a link, then mark Completed. Use conditions for the status-specific subject and body, variables for request/event IDs, and an Apply to each loop. Do not include other employees' data. Configure Try/Catch/run-after and bounded retries.

Delivery is at least once: a successful email followed by a failed ledger write can produce a duplicate on recovery. Record the provider message/operation reference when available, and manually reconcile ambiguous sends. Do not claim exactly-once email delivery.

## Flow 3: Daily pending reminder

Trigger: recurrence once daily at 09:00 in the configured school/demo timezone.

Compute `cutoff = addHours(utcNow(), -int(ReminderAgeHours))`. Query requests still Pending with submittedAt older than cutoff, with pagination. For each one, re-read status and claim `reminder:<request-id>:<local-date>`. Send one reminder to the verified manager and mark Completed. A cancelled/decided request is skipped. Use the same failure handling and a maximum of three transient retries; do not retry validation/authorization failures as transient errors.

## Test and export

Keep flows off during automated ERP tests. Use only mailboxes controlled by the testers for deliberate cloud tests. Verify duplicate events, cancelled requests, rejected requests, missing configuration, gateway outages, expired credentials and stale approvals. After successful tests, export the actual solution/flow ZIPs, add redacted designer screenshots and record connection/environment requirements. Do not invent connection IDs or produce a fake import package.
