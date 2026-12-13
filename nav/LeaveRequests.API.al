namespace LeaveManagement;

page 50106 "Leave Requests API"
{
    PageType = API;
    APIPublisher = 'yassinemathlouthi';
    APIGroup = 'leaveManagement';
    APIVersion = 'v1.0';
    EntityName = 'leaveRequest';
    EntitySetName = 'leaveRequests';
    SourceTable = "Leave Request";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    Extensible = false;
    Permissions = tabledata "Leave Request" = RIMD;
    layout
    {
        area(Content)
        {
            repeater(Requests)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(entryNumber; Rec."Entry No.") { Editable = false; }
                field(employeeName; Rec."Employee Name") { }
                field(employeeEmail; Rec."Employee Email") { }
                field(startDate; Rec."Start Date") { }
                field(endDate; Rec."End Date") { }
                field(reason; Rec.Reason) { }
                field(status; Rec.Status) { Editable = false; }
                field(managerEmail; Rec."Manager Email") { }
                field(decisionComment; Rec."Decision Comment") { Editable = false; }
                field(submittedAt; Rec."Submitted At") { Editable = false; }
                field(decidedAt; Rec."Decided At") { Editable = false; }
                field(decidedBy; Rec."Decided By") { Editable = false; }
                field(cancelledAt; Rec."Cancelled At") { Editable = false; }
                field(ownerId; Rec.SystemCreatedBy) { Editable = false; }
                field(modifiedAt; Rec.SystemModifiedAt) { Editable = false; }
            }
        }
    }
    trigger OnOpenPage()
    var
        Access: Codeunit "Leave Access";
    begin
        Access.FilterRequests(Rec);
    end;
    trigger OnAfterGetRecord()
    var
        Access: Codeunit "Leave Access";
    begin
        if Rec."Entry No." <> 0 then
            Access.CheckRequestAccess(Rec);
    end;
    trigger OnModifyRecord(): Boolean
    var
        Access: Codeunit "Leave Access";
    begin
        Access.CheckRequestAccess(Rec);
        exit(true);
    end;
    trigger OnDeleteRecord(): Boolean
    var
        Access: Codeunit "Leave Access";
    begin
        Access.CheckRequestAccess(Rec);
        exit(true);
    end;

    [ServiceEnabled]
    procedure submit(var ActionContext: WebServiceActionContext)
    var
        Management: Codeunit "Leave Request Management";
    begin
        Management.SubmitForApproval(Rec);
        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"Leave Requests API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;

    [ServiceEnabled]
    procedure approve(comment: Text[250]; var ActionContext: WebServiceActionContext)
    var
        Management: Codeunit "Leave Request Management";
    begin
        Management.Approve(Rec, comment);
        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"Leave Requests API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;

    [ServiceEnabled]
    procedure reject(comment: Text[250]; var ActionContext: WebServiceActionContext)
    var
        Management: Codeunit "Leave Request Management";
    begin
        Management.Reject(Rec, comment);
        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"Leave Requests API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;

    [ServiceEnabled]
    procedure cancel(var ActionContext: WebServiceActionContext)
    var
        Management: Codeunit "Leave Request Management";
    begin
        Management.Cancel(Rec);
        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"Leave Requests API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;
}
