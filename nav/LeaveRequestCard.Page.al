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
            }
            group(Tracking)
            {
                Editable = false;
                field(CalendarDays; Rec.CalendarDays()) { ApplicationArea = All; Caption = 'Calendar Days'; }
                field("Submitted At"; Rec."Submitted At") { ApplicationArea = All; }
                field("Decided At"; Rec."Decided At") { ApplicationArea = All; }
                field("Decided By"; Rec."Decided By") { ApplicationArea = All; }
                field("Cancelled At"; Rec."Cancelled At") { ApplicationArea = All; }
                field("Decision Comment"; Rec."Decision Comment") { ApplicationArea = All; MultiLine = true; }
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
                    DecisionDialog: Page "Leave Decision";
                begin
                    Clear(DecisionDialog);
                    if DecisionDialog.RunModal() <> Action::OK then
                        exit;
                    LeaveRequestManagement.Approve(Rec, DecisionDialog.GetComment());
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
                    DecisionDialog: Page "Leave Decision";
                begin
                    Clear(DecisionDialog);
                    if DecisionDialog.RunModal() <> Action::OK then
                        exit;
                    LeaveRequestManagement.Reject(Rec, DecisionDialog.GetComment());
                    CurrPage.Update(false);
                end;
            }
            action(CancelRequest)
            {
                Caption = 'Cancel Request';
                ApplicationArea = All;
                Enabled = (Rec.Status = "Leave Request Status"::Draft) or (Rec.Status = "Leave Request Status"::Pending);
                ToolTip = 'Cancel your draft or pending request. Managers can cancel any draft or pending request.';
                trigger OnAction()
                var
                    Management: Codeunit "Leave Request Management";
                begin
                    CurrPage.SaveRecord();
                    if not Confirm('Cancel this leave request?', false) then
                        exit;
                    Management.Cancel(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ViewHistory)
            {
                Caption = 'History';
                ApplicationArea = All;
                RunObject = page "Leave Request History";
                RunPageLink = "Request ID" = field(SystemId);
                ToolTip = 'View the recorded workflow transitions for this request.';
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
