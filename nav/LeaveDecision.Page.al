namespace LeaveManagement;

page 50104 "Leave Decision"
{
    Caption = 'Decision Comment';
    PageType = StandardDialog;
    layout
    {
        area(Content)
        {
            group(Decision)
            {
                field(Comment; DecisionComment)
                {
                    ApplicationArea = All;
                    Caption = 'Comment';
                    MultiLine = true;
                    ToolTip = 'Enter a decision comment. A reason is required for rejection.';
                }
            }
        }
    }
    procedure GetComment(): Text[250]
    begin
        exit(DecisionComment);
    end;
    var
        DecisionComment: Text[250];
}
