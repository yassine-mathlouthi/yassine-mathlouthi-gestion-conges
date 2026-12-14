# Power Automate export packages

These supplied packages are preserved without modifying their contents. Credentials must be configured through connections when importing them.

| Package | Definition observed |
| --- | --- |
| `leave-request-approval.zip` | Manual trigger, approval request, outcome condition, Business Central approve/reject actions, and an email action configured after failure or timeout. |
| `leave-request-notification.zip` | Manual trigger and an Outlook email action. |
| `leave-request-reminder.zip` | Scheduled trigger, Business Central request list, loop with pending-status condition, reminder email, and an email action configured after failure or timeout. |

Import through Power Automate's package import interface and select the intended existing connections for LeaveManagement, Office 365 Outlook and Standard approvals where required. Keep employee CRUD connections separate from the manager connection used to decide requests. Check recipients and recurrence before enabling flows.

Successful import, live execution, duplicate prevention, complete pagination and end-to-end acceptance remain to be verified. These exports should not be interpreted as evidence that every requirement in the parent build guide has been implemented.
