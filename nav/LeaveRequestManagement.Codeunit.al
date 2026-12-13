namespace LeaveManagement;

codeunit 50101 "Leave Request Management"
{
    Permissions = tabledata "Leave Request" = RIMD;

    procedure SubmitForApproval(var LeaveRequest: Record "Leave Request")
    begin
        LeaveRequest.ChangeWorkflowStatus("Leave Request Status"::Pending, '');
    end;

    procedure Approve(var LeaveRequest: Record "Leave Request"; Comment: Text[250])
    begin
        LeaveRequest.ChangeWorkflowStatus("Leave Request Status"::Approved, Comment);
    end;

    procedure Reject(var LeaveRequest: Record "Leave Request"; Comment: Text[250])
    begin
        LeaveRequest.ChangeWorkflowStatus("Leave Request Status"::Rejected, Comment);
    end;

    procedure Cancel(var LeaveRequest: Record "Leave Request")
    begin
        LeaveRequest.ChangeWorkflowStatus("Leave Request Status"::Cancelled, '');
    end;
}
