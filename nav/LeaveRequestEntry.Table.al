namespace LeaveManagement;

table 50103 "Leave Request Entry"
{
    Caption = 'Leave Request Entry';
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Request ID"; Guid) { }
        field(3; "Request No."; Integer) { }
        field(4; "Owner ID"; Guid) { }
        field(5; "Previous Status"; Enum "Leave Request Status") { }
        field(6; "New Status"; Enum "Leave Request Status") { }
        field(7; "Performed At"; DateTime) { }
        field(8; "Performed By"; Code[50]) { }
        field(9; Comment; Text[250]) { }
        field(10; "Employee Email"; Text[100]) { }
        field(11; "Manager Email"; Text[100]) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(Request; "Request ID", "Entry No.") { }
        key(Owner; "Owner ID", "Entry No.") { }
    }
    trigger OnModify()
    begin
        Error(ImmutableErr);
    end;
    trigger OnDelete()
    begin
        Error(ImmutableErr);
    end;
    trigger OnRename()
    begin
        Error(ImmutableErr);
    end;
    var
        ImmutableErr: Label 'Workflow history entries cannot be changed or deleted.';
}
