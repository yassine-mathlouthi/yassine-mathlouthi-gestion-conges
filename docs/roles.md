# Role configuration

## Initial setup

1. Publish the extension while signed in as the sandbox administrator.
2. Search Business Central for **Leave User Setup**.
3. Add the administrator's exact Business Central login (for example, `ADMIN`).
4. Select **Manager**, enable the assignment, and leave the page to save.

`LEAVE EMPLOYEE` grants access to the request pages and request data, with read-only access to role assignments. `LEAVE MANAGER` includes employee permissions and adds access to maintain role assignments. These extension permission sets supplement the base Business Central permissions required to sign in.

## Current limits

This change introduces role configuration and permission sets only. Workflow manager checks and employee record isolation are not enabled yet. Do not use the extension with real data or treat the employee permission set as providing record-level isolation. The sandbox administrator currently retains SUPER permissions, so that account cannot demonstrate a least-privilege employee role.

The next implementation step will use these assignments to enforce workflow decisions and employee ownership. Separate demo accounts will then be needed for role testing.
