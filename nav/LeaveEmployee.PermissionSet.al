namespace LeaveManagement;

permissionset 50101 "LEAVE EMPLOYEE"
{
    Assignable = true;
    Caption = 'Leave Employee';
    Permissions =
        tabledata "Leave Request" = RIMD,
        table "Leave Request" = X,
        tabledata "Leave User Setup" = R,
        table "Leave User Setup" = X,
        page "Leave Requests" = X,
        page "Leave Request Card" = X,
        codeunit "Leave Request Management" = X;
}
