# Power Apps exports

`leave-management-app.zip` is the supplied Power Apps canvas import package, archived without modifying its contents.

- Package display name: **Leave-Management-ERP**.
- Application display name: **Leave Management**.
- Requires the **LeaveManagement** custom connector in the destination environment; configure its gateway and per-user Business Central connection separately.
- The embedded `.msapp` contains one blank **Screen1**, with header, main and footer layout containers. It does not contain the working request gallery or the planned four-screen workflow.

To capture the working application, save the latest changes in Power Apps Studio and export that saved version from the maker portal. Verify that the expected screens and formulas are present before replacing this archive. The backend AL source and deployment scripts remain in the repository's `nav/` and `scripts/` directories.
