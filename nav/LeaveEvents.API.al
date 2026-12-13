namespace LeaveManagement;

page 50107 "Leave Events API"
{
    PageType = API;
    APIPublisher = 'yassinemathlouthi';
    APIGroup = 'leaveManagement';
    APIVersion = 'v1.0';
    EntityName = 'leaveEvent';
    EntitySetName = 'leaveEvents';
    SourceTable = "Leave Request Entry";
    ODataKeyFields = SystemId;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;
    Permissions = tabledata "Leave Request Entry" = R;
    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(entryNumber; Rec."Entry No.") { Editable = false; }
                field(requestId; Rec."Request ID") { Editable = false; }
                field(requestNumber; Rec."Request No.") { Editable = false; }
                field(ownerId; Rec."Owner ID") { Editable = false; }
                field(previousStatus; Rec."Previous Status") { Editable = false; }
                field(newStatus; Rec."New Status") { Editable = false; }
                field(performedAt; Rec."Performed At") { Editable = false; }
                field(performedBy; Rec."Performed By") { Editable = false; }
                field(comment; Rec.Comment) { Editable = false; }
                field(employeeEmail; Rec."Employee Email") { Editable = false; }
                field(managerEmail; Rec."Manager Email") { Editable = false; }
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
