namespace LeaveManagement;

codeunit 50102 "Leave Access"
{
    procedure RequireEnabledUser()
    var
        Setup: Record "Leave User Setup";
    begin
        if not Setup.Get(UserId()) then
            Error(MissingSetupErr, UserId());
        Setup.TestField(Enabled, true);
    end;

    procedure IsManager(): Boolean
    var
        Setup: Record "Leave User Setup";
    begin
        if not Setup.Get(UserId()) then
            exit(false);
        exit(Setup.Enabled and (Setup.Role = Setup.Role::Manager));
    end;

    procedure RequireManager()
    begin
        RequireEnabledUser();
        if not IsManager() then
            Error(ManagerRequiredErr);
    end;

    procedure CheckRequestAccess(LeaveRequest: Record "Leave Request")
    begin
        RequireEnabledUser();
        if not IsManager() then
            if LeaveRequest.SystemCreatedBy <> UserSecurityId() then
                Error(NotOwnerErr);
    end;

    procedure FilterRequests(var LeaveRequest: Record "Leave Request")
    var
        PreviousFilterGroup: Integer;
    begin
        RequireEnabledUser();
        if IsManager() then
            exit;
        PreviousFilterGroup := LeaveRequest.FilterGroup();
        LeaveRequest.FilterGroup(2);
        LeaveRequest.SetRange(SystemCreatedBy, UserSecurityId());
        LeaveRequest.FilterGroup(PreviousFilterGroup);
    end;

    procedure FilterEntries(var Entry: Record "Leave Request Entry")
    var
        PreviousFilterGroup: Integer;
    begin
        RequireEnabledUser();
        if IsManager() then
            exit;
        PreviousFilterGroup := Entry.FilterGroup();
        Entry.FilterGroup(2);
        Entry.SetRange("Owner ID", UserSecurityId());
        Entry.FilterGroup(PreviousFilterGroup);
    end;

    procedure CheckEntryAccess(Entry: Record "Leave Request Entry")
    begin
        RequireEnabledUser();
        if not IsManager() then
            if Entry."Owner ID" <> UserSecurityId() then
                Error(NotOwnerErr);
    end;

    var
        MissingSetupErr: Label 'User %1 must have an enabled entry in Leave User Setup.', Comment = '%1 = Business Central user ID';
        ManagerRequiredErr: Label 'Only an enabled leave manager can approve or reject requests.';
        NotOwnerErr: Label 'You can only access leave requests created by your own account.';
}
