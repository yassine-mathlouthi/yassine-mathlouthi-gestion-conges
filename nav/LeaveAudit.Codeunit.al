namespace LeaveManagement;

codeunit 50103 "Leave Audit"
{
    Permissions = tabledata "Leave Request Entry" = RI;

    internal procedure RecordTransition(Request: Record "Leave Request"; PreviousStatus: Enum "Leave Request Status")
    var
        Entry: Record "Leave Request Entry";
    begin
        Entry.Init();
        Entry."Request ID" := Request.SystemId;
        Entry."Request No." := Request."Entry No.";
        Entry."Owner ID" := Request.SystemCreatedBy;
        Entry."Previous Status" := PreviousStatus;
        Entry."New Status" := Request.Status;
        Entry."Performed At" := CurrentDateTime();
        Entry."Performed By" := CopyStr(UserId(), 1, MaxStrLen(Entry."Performed By"));
        Entry.Comment := Request."Decision Comment";
        Entry."Employee Email" := Request."Employee Email";
        Entry."Manager Email" := Request."Manager Email";
        Entry.Insert(true);
    end;
}
