namespace LeaveManagement;

permissionset 50101 "LEAVE EMPLOYEE"
{
    Assignable = true;
    Caption = 'Leave Employee';
    Permissions =
        tabledata "Leave Request" = rimd,
        table "Leave Request" = X,
        tabledata "Leave User Setup" = R,
        table "Leave User Setup" = X,
        page "Leave Requests" = X,
        page "Leave Request Card" = X,
        codeunit "Leave Request Management" = X,
        codeunit "Leave Access" = X,
        tabledata "Leave Request Entry" = ri,
        table "Leave Request Entry" = X,
        codeunit "Leave Audit" = X,
        page "Leave Decision" = X,
        page "Leave Request History" = X,
        page "Leave Requests API" = X,
        page "Leave Events API" = X,
        page "Leave Identity API" = X,
        report "Leave Requests Report" = X;
}
