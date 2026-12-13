# Roles and request ownership

## Setup

In **Leave User Setup**, register the exact Business Central login names:

| User ID | Role | Enabled |
| --- | --- | --- |
| ADMIN | Manager | Yes |
| EMPLOYEE | Employee | Yes |

Assign the demo employee the base `D365 BASIC` permission set plus `LEAVE EMPLOYEE`. Keep `SUPER` on the sandbox administrator for environment administration. `LEAVE MANAGER` includes the employee permission set and adds role-maintenance permissions; only grant it to users trusted to manage role assignments.

## Enforcement

- An enabled role assignment is required to open request pages and perform operations.
- Employees see requests created by their own Business Central account, identified by the system-managed creator GUID, not the editable employee name or email.
- Managers see all requests. Existing records created by ADMIN therefore stay visible to ADMIN and disappear from the employee's list.
- Ownership is checked again when reading a card and when modifying, deleting, or submitting a request.
- Only managers can approve or reject, and only from Pending Approval. The server checks this even if an action is called outside its visible button.
- Direct request data access in `LEAVE EMPLOYEE` is indirect. The checked pages, APIs, report and workflow objects provide scoped object permissions. API workflow handlers and the table transition method use same-extension method-scoped permissions; they still validate enabled role, ownership and transition rules. No direct employee table read grant was added.
- Normal edits and deletions require Draft status. Status transitions go through the validated table procedure.
- Any enabled Manager can decide a pending request; Manager Email is currently a notification address, not an assigned-approver authorization rule.
- Additional permission sets can expand access. An account with SUPER or another extension granting unrestricted table access is not a least-privilege employee. Future APIs and reports must use the same authorization rules.

## Manual acceptance checks after publishing

These checks remain pending unless explicitly recorded below.

1. ADMIN can still see both existing demo requests.
2. EMPLOYEE starts with an empty list, creates a new draft, and can edit and delete that draft.
3. EMPLOYEE cannot open an ADMIN-created request using its copied card link.
4. EMPLOYEE submits a complete draft: it becomes Pending Approval and is read-only.
5. EMPLOYEE has no Approve or Reject actions.
6. ADMIN sees the submitted employee request and can approve or reject it.
7. EMPLOYEE sees the updated status on their own request.
8. A disabled or missing role assignment prevents opening the request pages.
9. A missing required field or an end date before the start date prevents submission.
10. An already decided request cannot be decided a second time or edited as a draft.

Compilation is verified locally. Two-account runtime tests must be completed in the sandbox after publishing this change.
