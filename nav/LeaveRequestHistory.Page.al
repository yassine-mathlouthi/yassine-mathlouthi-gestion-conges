namespace LeaveManagement;

page 50105 "Leave Request History"
{
    Caption = 'Leave Request History';
    PageType = List;
    SourceTable = "Leave Request Entry";
    ApplicationArea = All;
    UsageCategory = History;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Permissions = tabledata "Leave Request Entry" = R;
    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Request No."; Rec."Request No.") { ApplicationArea = All; }
                field("Previous Status"; Rec."Previous Status") { ApplicationArea = All; }
                field("New Status"; Rec."New Status") { ApplicationArea = All; }
                field("Performed At"; Rec."Performed At") { ApplicationArea = All; }
                field("Performed By"; Rec."Performed By") { ApplicationArea = All; }
                field(Comment; Rec.Comment) { ApplicationArea = All; }
            }
        }
    }
    trigger OnOpenPage()
    var
        Access: Codeunit "Leave Access";
    begin
        Access.FilterEntries(Rec);
    end;
    trigger OnAfterGetRecord()
    var
        Access: Codeunit "Leave Access";
    begin
        Access.CheckEntryAccess(Rec);
    end;
}
