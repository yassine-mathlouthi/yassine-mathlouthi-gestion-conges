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
}
