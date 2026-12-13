# User guide

## Employee

1. Sign in as EMPLOYEE in an InPrivate browser and open Leave Requests.
2. Select New. Enter fictitious employee details, dates, reason and the configured demo manager address.
3. Return to the list to save a Draft, or select Submit for Approval when the form is complete.
4. Drafts can be edited or deleted. Submitted requests are locked.
5. Use Cancel Request to withdraw a Draft or Pending Approval request. Cancelled requests are retained.
6. Refresh to see the manager decision. Read its comment and tracking fields on the card.
7. Open History to inspect state transitions. Older records created before audit logging was added do not gain invented historical events.

The list contains only records created by the authenticated employee account. Typing another employee's name does not change the record owner.

## Manager

1. Sign in with the enabled Manager account.
2. Open a Pending Approval request.
3. Select Approve or Reject. Enter an optional approval comment or a required rejection reason.
4. Confirm the decision. The resulting status, actor and timestamp are saved, and a history event is added.
5. A second decision on the same terminal request is rejected. There is no reopen action in this scope.

## Report

Select Leave Requests Report from the list or use Alt+Q. Set employee/date/status filters. Choose HTML for a printable report or CSV for exported rows. Open HTML in a browser to print or save as PDF. The report shows only accessible requests and counts inclusive calendar days, including weekends.

## Common issues

| Message or symptom | Action |
| --- | --- |
| Enabled setup entry required | Ask the sandbox admin to check Leave User Setup |
| Empty employee list | Create a request in the employee session; ADMIN's requests belong to ADMIN |
| Missing Approve/Reject buttons | Expected for employees; also check that the current role is enabled |
| Date validation error | End date must be on or after start date |
| Cannot change pending request | Cancel and create a corrected request instead |
| Request rejected but no email | ERP does not send email; cloud flow setup/test is separate |
| Cannot sign in | Use the URL including `tenant=default`, and verify Docker/container are running |
