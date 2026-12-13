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
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        LeaveAccess: Codeunit "Leave Access";
    begin
        LeaveAccess.RequireEnabledUser();
        TestField(Status, "Leave Request Status"::Draft);
        ValidateDates();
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

    procedure ChangeWorkflowStatus(NewStatus: Enum "Leave Request Status")
    var
        LeaveAccess: Codeunit "Leave Access";
    begin
        LockTable();
        Get("Entry No.");
        LeaveAccess.CheckRequestAccess(Rec);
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
                end;
            "Leave Request Status"::Approved, "Leave Request Status"::Rejected:
                begin
                    LeaveAccess.RequireManager();
                    TestField(Status, "Leave Request Status"::Pending);
                end;
            else
                Error(InvalidTransitionErr);
        end;
        Status := NewStatus;
        WorkflowChange := true;
        Modify(true);
        WorkflowChange := false;
    end;

    local procedure ValidateDates()
    begin
        if ("Start Date" <> 0D) and ("End Date" <> 0D) then
            if "End Date" < "Start Date" then
                Error(InvalidDatesErr);
    end;

    var
        WorkflowChange: Boolean;
        RenameErr: Label 'A leave request entry number cannot be changed.';
        InvalidTransitionErr: Label 'This workflow status change is not supported.';
        InvalidDatesErr: Label 'End date must be on or after start date.';
}
