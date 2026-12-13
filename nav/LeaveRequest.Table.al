namespace LeaveManagement;

table 50101 "Leave Request"
{
    Caption = 'Leave Request';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            Editable = false;
        }
        field(2; "Employee Name"; Text[100])
        {
            Caption = 'Employee Name';
        }
        field(3; "Employee Email"; Text[100])
        {
            Caption = 'Employee Email';
            ExtendedDatatype = EMail;
        }
        field(4; "Start Date"; Date)
        {
            Caption = 'Start Date';

            trigger OnValidate()
            begin
                ValidateDates();
            end;
        }
        field(5; "End Date"; Date)
        {
            Caption = 'End Date';

            trigger OnValidate()
            begin
                ValidateDates();
            end;
        }
        field(6; Reason; Text[250])
        {
            Caption = 'Reason';
        }
        field(7; Status; Enum "Leave Request Status")
        {
            Caption = 'Status';
            Editable = false;
        }
        field(8; "Manager Email"; Text[100])
        {
            Caption = 'Manager Email';
            ExtendedDatatype = EMail;
        }
        field(9; "Decision Comment"; Text[250])
        {
            Caption = 'Decision Comment';
            Editable = false;
        }
        field(10; "Submitted At"; DateTime) { Caption = 'Submitted At'; Editable = false; }
        field(11; "Decided At"; DateTime) { Caption = 'Decided At'; Editable = false; }
        field(12; "Decided By"; Code[50]) { Caption = 'Decided By'; Editable = false; }
        field(13; "Cancelled At"; DateTime) { Caption = 'Cancelled At'; Editable = false; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(Owner; SystemCreatedBy, Status) { }
        key(PendingAge; Status, "Submitted At") { }
    }

    trigger OnInsert()
    var
        LeaveAccess: Codeunit "Leave Access";
    begin
        LeaveAccess.RequireEnabledUser();
        TestField(Status, "Leave Request Status"::Draft);
        ValidateDates();
        "Decision Comment" := '';
        "Submitted At" := 0DT;
        "Decided At" := 0DT;
        "Decided By" := '';
        "Cancelled At" := 0DT;
    end;

    trigger OnModify()
    var
        LeaveAccess: Codeunit "Leave Access";
        IsWorkflowChange: Boolean;
    begin
        IsWorkflowChange := WorkflowChange;
        WorkflowChange := false;
        LeaveAccess.CheckRequestAccess(Rec);
        if not IsWorkflowChange then begin
            xRec.TestField(Status, "Leave Request Status"::Draft);
            TestField(Status, xRec.Status);
            TestField("Decision Comment", xRec."Decision Comment");
            TestField("Submitted At", xRec."Submitted At");
            TestField("Decided At", xRec."Decided At");
            TestField("Decided By", xRec."Decided By");
            TestField("Cancelled At", xRec."Cancelled At");
        end;
        ValidateDates();
    end;

    trigger OnRename()
    begin
        Error(RenameErr);
    end;

    trigger OnDelete()
    var
        LeaveAccess: Codeunit "Leave Access";
    begin
        LeaveAccess.CheckRequestAccess(Rec);
        TestField(Status, "Leave Request Status"::Draft);
    end;

    // A table procedure is its own permission scope. Elevate only this checked
    // transition; callers still need an enabled role and access to this request.
    [InherentPermissions(PermissionObjectType::TableData, Database::"Leave Request", 'RM', InherentPermissionsScope::Permissions)]
    procedure ChangeWorkflowStatus(NewStatus: Enum "Leave Request Status"; DecisionComment: Text[250])
    var
        LeaveAccess: Codeunit "Leave Access";
        LeaveAudit: Codeunit "Leave Audit";
        PreviousStatus: Enum "Leave Request Status";
    begin
        LockTable();
        Get("Entry No.");
        LeaveAccess.CheckRequestAccess(Rec);
        PreviousStatus := Status;
        case NewStatus of
            "Leave Request Status"::Pending:
                begin
                    TestField(Status, "Leave Request Status"::Draft);
                    TestField("Employee Name");
                    TestField("Employee Email");
                    TestField("Start Date");
                    TestField("End Date");
                    TestField(Reason);
                    TestField("Manager Email");
                    ValidateEmail("Employee Email");
                    ValidateEmail("Manager Email");
                    "Submitted At" := CurrentDateTime();
                end;
            "Leave Request Status"::Approved, "Leave Request Status"::Rejected:
                begin
                    LeaveAccess.RequireManager();
                    TestField(Status, "Leave Request Status"::Pending);
                    if (NewStatus = "Leave Request Status"::Rejected) and (DelChr(DecisionComment, '=', ' ') = '') then
                        Error(RejectionReasonErr);
                    "Decision Comment" := DecisionComment;
                    "Decided At" := CurrentDateTime();
                    "Decided By" := CopyStr(UserId(), 1, MaxStrLen("Decided By"));
                end;
            "Leave Request Status"::Cancelled:
                begin
                    if not (Status in ["Leave Request Status"::Draft, "Leave Request Status"::Pending]) then
                        Error(CannotCancelErr);
                    "Cancelled At" := CurrentDateTime();
                end;
            else
                Error(InvalidTransitionErr);
        end;
        ValidateDates();
        Status := NewStatus;
        WorkflowChange := true;
        Modify(true);
        WorkflowChange := false;
        LeaveAudit.RecordTransition(Rec, PreviousStatus);
    end;

    procedure CalendarDays(): Integer
    begin
        if ("Start Date" = 0D) or ("End Date" = 0D) then
            exit(0);
        exit("End Date" - "Start Date" + 1);
    end;

    local procedure ValidateEmail(Email: Text)
    begin
        if (StrPos(Email, '@') < 2) or (StrPos(Email, ' ') > 0) or Email.EndsWith('@') then
            Error(InvalidEmailErr);
    end;

    local procedure ValidateDates()
    begin
        if ("Start Date" <> 0D) and ("End Date" <> 0D) then
            if "End Date" < "Start Date" then
                Error(InvalidDatesErr);
    end;

    var
        WorkflowChange: Boolean;
        InvalidEmailErr: Label 'Enter an email address with a user name and domain, without spaces.';
        RejectionReasonErr: Label 'Enter a reason for rejecting the request.';
        CannotCancelErr: Label 'Only a draft or pending request can be cancelled.';
        RenameErr: Label 'A leave request entry number cannot be changed.';
        InvalidTransitionErr: Label 'This workflow status change is not supported.';
        InvalidDatesErr: Label 'End date must be on or after start date.';
}
