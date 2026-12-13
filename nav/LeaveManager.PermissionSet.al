namespace LeaveManagement;

permissionset 50102 "LEAVE MANAGER"
{
    Assignable = true;
    Caption = 'Leave Manager';
    IncludedPermissionSets = "LEAVE EMPLOYEE";
    Permissions =
        tabledata "Leave User Setup" = RIMD,
        page "Leave User Setup" = X;
}
