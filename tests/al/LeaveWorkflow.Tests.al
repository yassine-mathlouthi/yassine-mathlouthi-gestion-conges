namespace LeaveManagement.Tests;

using LeaveManagement;

codeunit 50140 "Leave Workflow Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    [Test]
    procedure CompleteDraftBecomesPending()
    var
        Request: Record "Leave Request";
        Management: Codeunit "Leave Request Management";
    begin
        SetRole(false);
        CreateDraft(Request);
        Management.SubmitForApproval(Request);
        Assert(Request.Status = "Leave Request Status"::Pending, 'Draft was not submitted.');
        Assert(Request."Submitted At" <> 0DT, 'Submission timestamp missing.');
        Assert(CountEvents(Request) = 1, 'Submission did not create one audit event.');
    end;

    [Test]
    procedure MissingReasonBlocksSubmission()
    var
        Request: Record "Leave Request";
        Management: Codeunit "Leave Request Management";
    begin
        SetRole(false);
        CreateDraft(Request);
        Request.Reason := '';
        Request.Modify(true);
        asserterror Management.SubmitForApproval(Request);
        Assert(StrPos(GetLastErrorText(), 'Reason') > 0, 'Expected missing reason error.');
    end;

    [Test]
    procedure EndBeforeStartIsRejected()
    var
        Request: Record "Leave Request";
    begin
        SetRole(false);
        CreateDraft(Request);
        asserterror Request.Validate("End Date", Request."Start Date" - 1);
        Assert(StrPos(GetLastErrorText(), 'End date') > 0, 'Expected invalid date error.');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure EmployeeCannotApproveOwnRequest()
    var
        Request: Record "Leave Request";
        Management: Codeunit "Leave Request Management";
    begin
        SetRole(false);
        CreateDraft(Request);
        Management.SubmitForApproval(Request);
        // AssertError rolls back the current transaction. Keep the fixture available
        // for the persistence checks; the runner's Function isolation still rolls
        // back this whole test, including this commit, when the test ends.
        Commit();
        asserterror Management.Approve(Request, 'Not allowed');
        Assert(StrPos(GetLastErrorText(), 'Only an enabled leave manager') > 0, 'Manager check was not applied.');
        Request.Get(Request."Entry No.");
        Assert(Request.Status = "Leave Request Status"::Pending, 'Denied approval changed the request.');
        Assert(CountEvents(Request) = 1, 'Denied approval created an audit event.');
    end;

    [Test]
    procedure ManagerApprovalRecordsDecision()
    var
        Request: Record "Leave Request";
        Management: Codeunit "Leave Request Management";
    begin
        SetRole(true);
        CreateDraft(Request);
        Management.SubmitForApproval(Request);
        Management.Approve(Request, 'Approved for demo');
        Assert(Request.Status = "Leave Request Status"::Approved, 'Approval failed.');
        Assert(Request."Decided At" <> 0DT, 'Decision timestamp missing.');
        Assert(Request."Decided By" = UserId(), 'Decision actor missing.');
        Assert(Request."Decision Comment" = 'Approved for demo', 'Decision comment missing.');
        Assert(CountEvents(Request) = 2, 'Expected submission and approval audit events.');
    end;

    [Test]
    procedure RejectionRequiresComment()
    var
        Request: Record "Leave Request";
        Management: Codeunit "Leave Request Management";
    begin
        SetRole(true);
        CreateDraft(Request);
        Management.SubmitForApproval(Request);
        asserterror Management.Reject(Request, '');
        Assert(StrPos(GetLastErrorText(), 'reason for rejecting') > 0, 'Expected rejection reason error.');
    end;

    [Test]
    procedure PendingRequestCanBeCancelled()
    var
        Request: Record "Leave Request";
        Management: Codeunit "Leave Request Management";
    begin
        SetRole(false);
        CreateDraft(Request);
        Management.SubmitForApproval(Request);
        Management.Cancel(Request);
        Assert(Request.Status = "Leave Request Status"::Cancelled, 'Cancellation failed.');
        Assert(Request."Cancelled At" <> 0DT, 'Cancellation timestamp missing.');
        Assert(CountEvents(Request) = 2, 'Cancellation audit entry missing.');
    end;

    [Test]
    procedure ApprovedRequestCannotBeCancelled()
    var
        Request: Record "Leave Request";
        Management: Codeunit "Leave Request Management";
    begin
        SetRole(true);
        CreateDraft(Request);
        Management.SubmitForApproval(Request);
        Management.Approve(Request, 'Approved');
        asserterror Management.Cancel(Request);
        Assert(StrPos(GetLastErrorText(), 'Only a draft or pending') > 0, 'Terminal state was not protected.');
    end;

    [Test]
    procedure PendingRequestCannotBeEdited()
    var
        Request: Record "Leave Request";
        Management: Codeunit "Leave Request Management";
    begin
        SetRole(false);
        CreateDraft(Request);
        Management.SubmitForApproval(Request);
        Request.Reason := 'Changed after submission';
        asserterror Request.Modify(true);
    end;

    [Test]
    procedure PendingRequestCannotBeDeleted()
    var
        Request: Record "Leave Request";
        Management: Codeunit "Leave Request Management";
    begin
        SetRole(false);
        CreateDraft(Request);
        Management.SubmitForApproval(Request);
        asserterror Request.Delete(true);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure HistoryCannotBeEditedOrDeleted()
    var
        Request: Record "Leave Request";
        Entry: Record "Leave Request Entry";
        Management: Codeunit "Leave Request Management";
    begin
        SetRole(true);
        CreateDraft(Request);
        Management.SubmitForApproval(Request);
        Entry.SetRange("Request ID", Request.SystemId);
        Entry.FindFirst();
        // Both expected errors must operate on the same persisted fixture.
        Commit();
        Entry.Comment := 'Tampered';
        asserterror Entry.Modify(true);
        Assert(StrPos(GetLastErrorText(), 'cannot be changed') > 0, 'History was editable.');
        asserterror Entry.Delete(true);
    end;

    [Test]
    procedure DisabledRoleBlocksAccess()
    var
        Setup: Record "Leave User Setup";
        Access: Codeunit "Leave Access";
    begin
        SetRole(false);
        Setup.Get(UserId());
        Setup.Enabled := false;
        Setup.Modify(true);
        asserterror Access.RequireEnabledUser();
    end;

    local procedure SetRole(Manager: Boolean)
    var
        Setup: Record "Leave User Setup";
    begin
        if not Setup.Get(UserId()) then begin
            Setup.Init();
            Setup."User ID" := CopyStr(UserId(), 1, MaxStrLen(Setup."User ID"));
            Setup.Insert(true);
        end;
        Setup.Enabled := true;
        if Manager then
            Setup.Role := Setup.Role::Manager
        else
            Setup.Role := Setup.Role::Employee;
        Setup.Modify(true);
    end;

    local procedure CreateDraft(var Request: Record "Leave Request")
    begin
        Request.Init();
        Request."Employee Name" := 'Synthetic Test Employee';
        Request."Employee Email" := 'employee@example.invalid';
        Request."Manager Email" := 'manager@example.invalid';
        Request."Start Date" := DMY2Date(10, 1, 2027);
        Request."End Date" := DMY2Date(12, 1, 2027);
        Request.Reason := 'Automated sandbox test';
        Request.Insert(true);
    end;

    local procedure CountEvents(Request: Record "Leave Request"): Integer
    var
        Entry: Record "Leave Request Entry";
    begin
        Entry.SetRange("Request ID", Request.SystemId);
        exit(Entry.Count());
    end;

    local procedure Assert(Condition: Boolean; Failure: Text)
    begin
        if not Condition then
            Error(Failure);
    end;
}
