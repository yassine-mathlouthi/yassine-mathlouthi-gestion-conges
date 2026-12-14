# Canvas app build guide

## Status

The LeaveManagement custom connector and employee connection have been tested in Power Apps. A saved canvas app displayed one real leave request using `$top: 1`; larger requests encountered timeouts. The four-screen application remains incomplete.

The supplied import package is archived at [`exports/leave-management-app.zip`](exports/leave-management-app.zip). Inspection of its embedded `.msapp` found only a blank `Screen1` with header, main and footer containers. This package does not capture the working request gallery. Export the latest saved application again before using the package as a functional deliverable. See [export notes](exports/README.md).

## Prerequisites

1. Publish and verify the ERP API.
2. Install/sign in to an on-premises data gateway that can resolve `bcdev`.
3. Import `connector/leave-management.openapi.json` as a custom connector named LeaveManagement. Configure gateway connectivity and authentication. The local HTTP host is for the demo machine only.
4. Each app user creates a BC-backed connection using their own demo identity. Do not share ADMIN's connection for employee CRUD.
5. Obtain the CRONUS FR company GUID with `scripts/Get-ApiConnection.ps1`.
6. Confirm the connector operation signatures and live API action/enum names in Studio before applying formulas. No password or connection secret belongs in formulas.

## Four screens

| Screen | Controls and behavior |
| --- | --- |
| `scrHome` | Title, connected BC user/role, clear error/loading text, navigation to My Requests and New Request; manager-only Approvals navigation |
| `scrMyRequests` | Gallery of the caller's accessible requests, status filter, refresh and Load more; select an item to open the form |
| `scrRequestForm` | Employee name/email, start/end dates, reason, manager email; Save Draft, Delete Draft, Submit, Cancel, Back; read-only status/tracking/comment for non-drafts |
| `scrApprovals` | Manager-only pending gallery, request detail and comment input; Approve/Reject; rejection requires nonblank reason |

Use a phone layout, a teal header, white content cards, consistent 16px spacing and labelled controls. Do not rely on color alone for status. Use `AccessibleLabel`, a logical tab order, error text and disabled buttons while a request is saving. All buttons must expose loading/error feedback; no success notification before the API returns success.

## Behavior

- On start, read the current BC identity through `GetIdentity`; this determines role display.
- Use the company GUID and `tenant=default` for every operation.
- CRUD uses the request API and the latest `@odata.etag` for update/delete.
- Saving creates/updates Draft only. Submission is a separate workflow action after save.
- Submit, Approve, Reject and Cancel are server actions; do not patch a status string.
- Refresh the selected record after each workflow action because HTTP 204 does not return a JSON record.
- Every list has explicit pagination and loading/error handling. Do not treat a limited local collection as all ERP rows.
- `scrApprovals.OnVisible` checks the backend role before loading pending data. Display restrictions supplement server checks; they do not replace them.

See `formulas.fx` for the property reference. The connector designer may normalize optional parameter names; use Studio's generated signature as the authority. Add one operation at a time when connecting to the actual gateway.

## Required export

After the four screens are functional and tested, save as **Leave Management**, publish only to the intended demo audience, and export a real `.msapp` or solution package. Add redacted screenshots of all four screens and the actual exported artifact. Source `.pa.yaml` files must come from Power Apps' supported export/Git integration; they are not hand-written substitutes for a tested app.

References: [Canvas source files](https://learn.microsoft.com/en-us/power-apps/maker/canvas-apps/power-apps-yaml), [custom connectors](https://learn.microsoft.com/en-us/connectors/custom-connectors/), [gateway management](https://learn.microsoft.com/en-us/power-apps/maker/canvas-apps/gateway-management).
