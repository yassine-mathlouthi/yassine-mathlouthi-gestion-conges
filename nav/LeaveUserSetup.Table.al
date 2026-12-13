namespace LeaveManagement;

table 50102 "Leave User Setup"
{
    Caption = 'Leave User Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "User ID"; Code[50])
        {
            Caption = 'User ID';
            NotBlank = true;
        }
        field(2; Role; Option)
        {
            Caption = 'Role';
            OptionMembers = Employee,Manager;
            OptionCaption = 'Employee,Manager';
        }
        field(3; Enabled; Boolean)
        {
            Caption = 'Enabled';
            InitValue = true;
        }
    }

    keys
    {
        key(PK; "User ID") { Clustered = true; }
    }
}
