namespace LeaveManagement;

page 50103 "Leave User Setup"
{
    Caption = 'Leave User Setup';
    PageType = List;
    SourceTable = "Leave User Setup";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(Users)
            {
                field("User ID"; Rec."User ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the exact Business Central login name, such as ADMIN. This is not the employee display name or email.';
                }
                field(Role; Rec.Role)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the user role in the leave management application.';
                }
                field(Enabled; Rec.Enabled)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the role assignment is active.';
                }
            }
        }
    }
}
