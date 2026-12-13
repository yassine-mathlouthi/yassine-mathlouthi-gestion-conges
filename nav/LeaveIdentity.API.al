namespace LeaveManagement;

page 50108 "Leave Identity API"
{
    PageType = API;
    APIPublisher = 'yassinemathlouthi';
    APIGroup = 'leaveManagement';
    APIVersion = 'v1.0';
    EntityName = 'leaveIdentity';
    EntitySetName = 'leaveIdentities';
    SourceTable = "Leave User Setup";
    ODataKeyFields = SystemId;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;
    layout
    {
        area(Content)
        {
            repeater(Identity)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(userId; Rec."User ID") { Editable = false; }
                field(role; Rec.Role) { Editable = false; }
                field(enabled; Rec.Enabled) { Editable = false; }
            }
        }
    }
    trigger OnOpenPage()
    var
        Access: Codeunit "Leave Access";
    begin
        Access.RequireEnabledUser();
        Rec.FilterGroup(2);
        Rec.SetRange("User ID", UserId());
        Rec.FilterGroup(0);
    end;
}
