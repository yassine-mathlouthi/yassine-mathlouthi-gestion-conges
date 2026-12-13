namespace LeaveManagement;

codeunit 50101 "Leave Request Management"
{
    procedure SubmitForApproval(var LeaveRequest: Record "Leave Request")
    begin
        LeaveRequest.LockTable();
        LeaveRequest.Get(LeaveRequest."Entry No.");
        LeaveRequest.TestField(Status, "Leave Request Status"::Draft);
        LeaveRequest.TestField("Employee Name");
        LeaveRequest.TestField("Employee Email");
        LeaveRequest.TestField("Start Date");
        LeaveRequest.TestField("End Date");
        LeaveRequest.TestField(Reason);
        LeaveRequest.TestField("Manager Email");
        LeaveRequest.Validate("End Date");
        LeaveRequest.Status := "Leave Request Status"::Pending;
        LeaveRequest.Modify(true);
    end;
    procedure Approve(var LeaveRequest: Record "Leave Request")
    begin
        SetDecision(LeaveRequest, "Leave Request Status"::Approved);
    end;

    procedure Reject(var LeaveRequest: Record "Leave Request")
    begin
        SetDecision(LeaveRequest, "Leave Request Status"::Rejected);
    end;

    local procedure SetDecision(var LeaveRequest: Record "Leave Request"; NewStatus: Enum "Leave Request Status")
    begin
        LeaveRequest.LockTable();
        LeaveRequest.Get(LeaveRequest."Entry No.");
        LeaveRequest.TestField(Status, "Leave Request Status"::Pending);
        LeaveRequest.Status := NewStatus;
        LeaveRequest.Modify(true);
    end;
}

