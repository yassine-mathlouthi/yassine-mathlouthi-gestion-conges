# API reference

The custom API is available after the extension is published and Business Central API services are enabled. It does not require manually publishing the API pages on the Web Services page.

Local base URL:

```text
http://bcdev:7048/BC/api/yassinemathlouthi/leaveManagement/v1.0
```

All examples use `?tenant=default`. Obtain the company GUID from `GET /companies?tenant=default`. Use the `CRONUS FR` company GUID, not its name, in the paths below. The integer entry number is a display reference; record URLs use the `id` GUID.

| Method | Relative path | Purpose |
| --- | --- | --- |
| GET | `/companies` | Discover accessible companies |
| GET | `/companies({companyId})/leaveIdentities` | Current BC identity and role |
| GET, POST | `/companies({companyId})/leaveRequests` | List visible requests or create a draft |
| GET, PATCH, DELETE | `/companies({companyId})/leaveRequests({id})` | Read, edit or delete an accessible draft |
| POST | `/companies({companyId})/leaveRequests({id})/Microsoft.NAV.submit` | Submit a complete draft |
| POST | `/companies({companyId})/leaveRequests({id})/Microsoft.NAV.approve` | Manager approval |
| POST | `/companies({companyId})/leaveRequests({id})/Microsoft.NAV.reject` | Manager rejection with a comment |
| POST | `/companies({companyId})/leaveRequests({id})/Microsoft.NAV.cancel` | Cancel an accessible draft or pending request |
| GET | `/companies({companyId})/leaveEvents` | Immutable workflow events visible to the caller |

The OpenAPI 2.0 definition is in `powerapps/connector/leave-management.openapi.json`. Confirm action names and enum serialization against the live `$metadata` after deployment. The AL object and contract compile/parse locally; endpoint behavior has not yet been verified in the sandbox.

## Create a draft

```json
{
  "employeeName": "Demo Employee",
  "employeeEmail": "employee@example.invalid",
  "startDate": "2027-01-10",
  "endDate": "2027-01-12",
  "reason": "Synthetic leave request",
  "managerEmail": "manager@example.invalid"
}
```

Use addresses controlled by the testers only when deliberately testing email. The `.invalid` examples do not receive notifications. Creating a draft does not submit it.

## Concurrency and actions

For PATCH and DELETE, send `If-Match` with the latest `@odata.etag` returned by GET. A stale version must be re-read rather than overwritten. Status and audit fields are read-only in the API. Use bound actions for workflow transitions; approve/reject bodies contain `{"comment":"Your decision"}`. A nonblank rejection comment is required. Successful update actions normally return HTTP 204 with no JSON body, so refresh the record afterward.

Actions re-read and lock the record before validating its current state. A second conflicting decision is rejected. Notifications and approval flows must handle that conflict, not retry decisions indiscriminately.

## Identity and gateway

The service authorizes the authenticated Business Central user. A Canvas user must have their own BC-backed connector connection; `User().Email` in a client formula is not proof of backend identity. A shared ADMIN connection would expose manager access and is not a substitute for per-user authentication.

The local HTTP endpoint is for a Windows sandbox only. Cloud Power Apps and Power Automate cannot resolve `bcdev` directly. Use an on-premises data gateway reachable from the machine hosting the sandbox. Configure the host/scheme and gateway according to the environment. Do not expose this HTTP endpoint publicly. Use HTTPS and appropriate authentication outside this local demo.

## Pagination and filters

List operations accept `$filter`, `$top`, `$skip`, and `$orderby`. Ownership filters are applied server-side in addition to caller-supplied filters. Use explicit pages of up to 100 records in the Canvas app and provide a Load more action. Do not present a first-page collection count as a total over the entire database. Flow processing must follow every `@odata.nextLink` or implement explicit pagination; never assume the first page is all events.

## References

- [Microsoft: custom APIs and publishing](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/webservices/publish-web-service)
- [Microsoft: service-enabled actions](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-creating-and-interacting-with-odatav4-bound-action)
- [Microsoft: custom connector gateway and authentication](https://learn.microsoft.com/en-us/connectors/custom-connectors/)
