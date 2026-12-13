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
    Permissions = tabledata "Leave Request" = RIMD;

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
    actions
    {
        area(Reporting)
        {
            action(ExportReport)
            {
                Caption = 'Leave Requests Report';
                ApplicationArea = All;
                RunObject = report "Leave Requests Report";
                ToolTip = 'Download a filtered printable report or CSV for requests you can access.';
            }
        }
    }
    trigger OnOpenPage()
    var
        LeaveAccess: Codeunit "Leave Access";
    begin
        LeaveAccess.FilterRequests(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        LeaveAccess: Codeunit "Leave Access";
    begin
        if Rec."Entry No." <> 0 then
            LeaveAccess.CheckRequestAccess(Rec);
    end;
}
