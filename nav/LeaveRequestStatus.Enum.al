namespace LeaveManagement;

enum 50101 "Leave Request Status"
{
    Extensible = false;

    value(0; Draft) { Caption = 'Draft'; }
    value(1; Pending) { Caption = 'Pending Approval'; }
    value(2; Approved) { Caption = 'Approved'; }
    value(3; Rejected) { Caption = 'Rejected'; }
    value(4; Cancelled) { Caption = 'Cancelled'; }
}
