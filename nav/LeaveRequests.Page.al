namespace LeaveManagement;

page 50101 "Leave Requests"
{
    Caption = 'Leave Requests';
    PageType = List;
    SourceTable = "Leave Request";
    UsageCategory = Lists;
    ApplicationArea = All;
    CardPageId = "Leave Request Card";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Requests)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field("Employee Name"; Rec."Employee Name") { ApplicationArea = All; }
                field("Start Date"; Rec."Start Date") { ApplicationArea = All; }
                field("End Date"; Rec."End Date") { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field("Manager Email"; Rec."Manager Email") { ApplicationArea = All; }
            }
        }
    }
}
