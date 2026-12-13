namespace LeaveManagement;

page 50102 "Leave Request Card"
{
    Caption = 'Leave Request';
    PageType = Card;
    SourceTable = "Leave Request";
    Permissions = tabledata "Leave Request" = RIMD;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Editable = Rec.Status = "Leave Request Status"::Draft;
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field("Employee Name"; Rec."Employee Name") { ApplicationArea = All; }
                field("Employee Email"; Rec."Employee Email") { ApplicationArea = All; }
                field("Start Date"; Rec."Start Date") { ApplicationArea = All; }
                field("End Date"; Rec."End Date") { ApplicationArea = All; }
                field(Reason; Rec.Reason) { ApplicationArea = All; MultiLine = true; }
                field("Manager Email"; Rec."Manager Email") { ApplicationArea = All; }
                field("Decision Comment"; Rec."Decision Comment")
                {
                    ApplicationArea = All;
                    Editable = false;
                    MultiLine = true;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ApproveRequest)
            {
                Visible = CurrentUserIsManager;
                Caption = 'Approve';
                ApplicationArea = All;
                Enabled = Rec.Status = "Leave Request Status"::Pending;
                ToolTip = 'Approve this pending leave request.';

                trigger OnAction()
                var
                    LeaveRequestManagement: Codeunit "Leave Request Management";
                begin
                    if not Confirm('Approve this leave request?', false) then
                        exit;
                    LeaveRequestManagement.Approve(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(RejectRequest)
            {
                Visible = CurrentUserIsManager;
                Caption = 'Reject';
                ApplicationArea = All;
                Enabled = Rec.Status = "Leave Request Status"::Pending;
                ToolTip = 'Reject this pending leave request.';

                trigger OnAction()
                var
                    LeaveRequestManagement: Codeunit "Leave Request Management";
                begin
                    if not Confirm('Reject this leave request?', false) then
                        exit;
                    LeaveRequestManagement.Reject(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(SubmitForApproval)
            {
                Caption = 'Submit for Approval';
                ApplicationArea = All;
                Image = SendApprovalRequest;
                Enabled = Rec.Status = "Leave Request Status"::Draft;
                ToolTip = 'Check the required fields and mark this request as pending approval.';

                trigger OnAction()
                var
                    LeaveRequestManagement: Codeunit "Leave Request Management";
                begin
                    CurrPage.SaveRecord();
                    LeaveRequestManagement.SubmitForApproval(Rec);
                    CurrPage.Update(false);
                    Message(SubmittedMsg);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        LeaveAccess: Codeunit "Leave Access";
    begin
        LeaveAccess.FilterRequests(Rec);
        CurrentUserIsManager := LeaveAccess.IsManager();
    end;

    trigger OnAfterGetRecord()
    var
        LeaveAccess: Codeunit "Leave Access";
    begin
        if Rec."Entry No." <> 0 then
            LeaveAccess.CheckRequestAccess(Rec);
    end;

    var
        CurrentUserIsManager: Boolean;
        SubmittedMsg: Label 'The request is now Pending Approval. Notifications will be added when the Power Automate flow is connected.';
}
