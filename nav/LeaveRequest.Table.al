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

    trigger OnDelete()
    begin
        TestField(Status, "Leave Request Status"::Draft);
    end;

    local procedure ValidateDates()
    begin
        if ("Start Date" <> 0D) and ("End Date" <> 0D) then
            if "End Date" < "Start Date" then
                Error(InvalidDatesErr);
    end;

    var
        InvalidDatesErr: Label 'End date must be on or after start date.';
}
