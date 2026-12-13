// Property reference for the Canvas app. Apply after importing and connecting the connector.
// This is not an exported or installed Canvas app. Operation signatures must be checked in Studio.
// Power Fx shown in en-US authoring syntax. Do not put passwords in this file.

// App.OnStart: configure the actual company GUID once, then initialize the backend identity.
Set(gblCompanyId, "REPLACE_WITH_CRONUS_COMPANY_GUID");
Set(gblBusy, true);
Set(gblError, Blank());
IfError(
    Set(gblIdentity, First(LeaveManagement.GetIdentity(gblCompanyId, {tenant: "default"}).value));
    Set(gblIsManager, gblIdentity.enabled && gblIdentity.role = "Manager"),
    Set(gblError, FirstError.Message);
    Set(gblIsManager, false)
);
Set(gblBusy, false);

// Manager navigation button.Visible
gblIsManager

// New request button.OnSelect
Set(gblSelected, Blank());
Navigate(scrRequestForm, ScreenTransition.Fade)

// My Requests first-page refresh. Keep a visible loaded-row count and Load more button.
Set(gblBusy, true);
Set(gblSkip, 0);
IfError(
    ClearCollect(colRequests, LeaveManagement.ListRequests(gblCompanyId, {tenant: "default", '$top': 100, '$skip': gblSkip, '$orderby': "entryNumber desc"}).value);
    Set(gblHasMore, CountRows(colRequests) = 100),
    Notify(FirstError.Message, NotificationType.Error)
);
Set(gblBusy, false);

// Gallery.OnSelect
Set(gblSelected, ThisItem);
Navigate(scrRequestForm, ScreenTransition.Fade)

// Input DisplayMode for request fields
If(IsBlank(gblSelected) || gblSelected.status = "Draft", DisplayMode.Edit, DisplayMode.View)

// Save Draft.OnSelect (rename control names to match the actual screen).
If(
    dpEnd.SelectedDate < dpStart.SelectedDate,
    Notify("End date must be on or after start date.", NotificationType.Error),
    Set(gblBusy, true);
    With({payload: {
        employeeName: Trim(txtEmployeeName.Text),
        employeeEmail: Trim(txtEmployeeEmail.Text),
        startDate: Text(dpStart.SelectedDate, "yyyy-mm-dd"),
        endDate: Text(dpEnd.SelectedDate, "yyyy-mm-dd"),
        reason: Trim(txtReason.Text),
        managerEmail: Trim(txtManagerEmail.Text)
    }},
        IfError(
            If(IsBlank(gblSelected),
                Set(gblSelected, LeaveManagement.CreateRequest(gblCompanyId, payload, {tenant: "default"})),
                Set(gblSelected, LeaveManagement.UpdateRequest(gblCompanyId, gblSelected.id, gblSelected.'@odata.etag', payload, {tenant: "default"}))
            );
            Notify("Draft saved", NotificationType.Success),
            Notify(FirstError.Message, NotificationType.Error)
        )
    );
    Set(gblBusy, false)
);

// Submit button: require a saved Draft and complete fields before invoking.
// Save the draft first and reload gblSelected so that submission uses the persisted values.
Set(gblBusy, true);
IfError(
    LeaveManagement.SubmitRequest(gblCompanyId, gblSelected.id, {tenant: "default"});
    Set(gblSelected, LeaveManagement.GetRequest(gblCompanyId, gblSelected.id, {tenant: "default"}));
    Notify("Submitted for approval", NotificationType.Success),
    Notify(FirstError.Message, NotificationType.Error)
);
Set(gblBusy, false);

// Delete Draft: call only after the screen's explicit delete confirmation.
// Keep the previous screen values until the server confirms deletion.
Set(gblBusy, true);
IfError(
    LeaveManagement.DeleteRequest(gblCompanyId, gblSelected.id, gblSelected.'@odata.etag', {tenant: "default"});
    Set(gblSelected, Blank());
    Navigate(scrMyRequests),
    Notify(FirstError.Message, NotificationType.Error)
);
Set(gblBusy, false);

// Cancel request: allow Draft/Pending, confirm, then refresh from the server.
IfError(
    LeaveManagement.CancelRequest(gblCompanyId, gblSelected.id, {tenant: "default"});
    Set(gblSelected, LeaveManagement.GetRequest(gblCompanyId, gblSelected.id, {tenant: "default"})),
    Notify(FirstError.Message, NotificationType.Error)
);

// Approvals screen.OnVisible: re-read identity before loading, not only at app startup.
IfError(
    Set(gblIdentity, First(LeaveManagement.GetIdentity(gblCompanyId, {tenant: "default"}).value));
    Set(gblIsManager, gblIdentity.enabled && gblIdentity.role = "Manager");
    If(!gblIsManager,
        Navigate(scrHome),
        ClearCollect(colPending, LeaveManagement.ListRequests(gblCompanyId, {tenant: "default", '$filter': "status eq 'Pending'", '$top': 100, '$orderby': "submittedAt asc"}).value)
    ),
    Notify(FirstError.Message, NotificationType.Error)
);

// Approve.OnSelect: use a separately selected pending record from colPending.
IfError(
    LeaveManagement.ApproveRequest(gblCompanyId, gblSelected.id, {comment: Trim(txtDecisionComment.Text)}, {tenant: "default"});
    Set(gblSelected, LeaveManagement.GetRequest(gblCompanyId, gblSelected.id, {tenant: "default"}));
    Notify("Approved", NotificationType.Success),
    Notify(FirstError.Message, NotificationType.Error)
);

// Reject.OnSelect
If(IsBlank(Trim(txtDecisionComment.Text)),
    Notify("Enter a rejection reason", NotificationType.Error),
    IfError(
        LeaveManagement.RejectRequest(gblCompanyId, gblSelected.id, {comment: Trim(txtDecisionComment.Text)}, {tenant: "default"});
        Set(gblSelected, LeaveManagement.GetRequest(gblCompanyId, gblSelected.id, {tenant: "default"}));
        Notify("Rejected", NotificationType.Success),
        Notify(FirstError.Message, NotificationType.Error)
    )
);

// All mutation buttons.DisplayMode
If(gblBusy, DisplayMode.Disabled, DisplayMode.Edit)

// NOTE: wire confirmation dialogs, resets and first-page refresh explicitly in Studio.
// Add paging to both lists. Do not ship formulas until app checker and two-account tests pass.
