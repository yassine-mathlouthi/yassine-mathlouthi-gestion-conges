namespace LeaveManagement;

using System.Utilities;

report 50101 "Leave Requests Report"
{
    Caption = 'Leave Requests Report';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;
    Permissions = tabledata "Leave Request" = R;

    dataset
    {
        dataitem(Request; "Leave Request")
        {
            RequestFilterFields = "Employee Name", "Start Date", "End Date", Status;

            trigger OnPreDataItem()
            var
                Access: Codeunit "Leave Access";
            begin
                Access.FilterRequests(Request);
            end;

            trigger OnAfterGetRecord()
            var
                Access: Codeunit "Leave Access";
            begin
                Access.CheckRequestAccess(Request);
                RequestCount += 1;
                TotalDays += Request.CalendarDays();
                if ExportFormat = ExportFormat::CSV then
                    Output += CSV(Format(Request."Entry No.")) + ',' + CSV(Request."Employee Name") + ',' +
                        CSV(Format(Request."Start Date", 0, 9)) + ',' + CSV(Format(Request."End Date", 0, 9)) + ',' +
                        CSV(Format(Request.CalendarDays())) + ',' + CSV(Format(Request.Status)) + ',' +
                        CSV(Request."Decision Comment") + NewLine
                else
                    Output += '<tr><td>' + Format(Request."Entry No.") + '</td><td>' + HTML(Request."Employee Name") +
                        '</td><td>' + Format(Request."Start Date", 0, 9) + '</td><td>' + Format(Request."End Date", 0, 9) +
                        '</td><td>' + Format(Request.CalendarDays()) + '</td><td>' + HTML(Format(Request.Status)) +
                        '</td><td>' + HTML(Request."Decision Comment") + '</td></tr>';
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(FormatChoice; ExportFormat)
                    {
                        ApplicationArea = All;
                        Caption = 'Export Format';
                        ToolTip = 'Download a printable HTML report or a CSV file. HTML can be printed to PDF from your browser.';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    var
        Access: Codeunit "Leave Access";
        LF: Char;
    begin
        Access.RequireEnabledUser();
        LF := 10;
        NewLine := Format(LF);
        RequestCount := 0;
        TotalDays := 0;
        if ExportFormat = ExportFormat::CSV then
            Output := 'Request,Employee,Start Date,End Date,Calendar Days,Status,Decision Comment' + NewLine
        else
            Output := '<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Leave Requests Report</title>' +
                '<style>body{font:14px Arial;margin:32px;color:#183044}h1{color:#126b70}table{border-collapse:collapse;width:100%}' +
                'th,td{border-bottom:1px solid #ccd9dc;padding:9px;text-align:left}th{background:#e5f2f2}' +
                '.meta{color:#52636e} @media print{body{margin:12mm}thead{display:table-header-group}tr{break-inside:avoid}}</style>' +
                '</head><body><h1>Leave Requests Report</h1><p class="meta">Company: ' + HTML(CompanyName()) +
                ' | Generated: ' + HTML(Format(CurrentDateTime())) + ' | User: ' + HTML(UserId()) +
                '</p><p>Calendar days include weekends. No leave-balance or payroll calculation is performed.</p>' +
                '<p>Filters: ' + HTML(Request.GetFilters()) + '</p><table><thead><tr><th>Request</th><th>Employee</th>' +
                '<th>Start</th><th>End</th><th>Days</th><th>Status</th><th>Decision Comment</th></tr></thead><tbody>';
    end;

    trigger OnPostReport()
    var
        Blob: Codeunit "Temp Blob";
        OutputStream: OutStream;
        InputStream: InStream;
        FileName: Text;
    begin
        if ExportFormat = ExportFormat::CSV then
            FileName := 'leave-requests.csv'
        else begin
            Output += '</tbody></table><p><strong>Requests: ' + Format(RequestCount) +
                ' | Total requested calendar days: ' + Format(TotalDays) + '</strong></p></body></html>';
            FileName := 'leave-requests.html';
        end;
        Blob.CreateOutStream(OutputStream, TextEncoding::UTF8);
        OutputStream.WriteText(Output);
        Blob.CreateInStream(InputStream, TextEncoding::UTF8);
        DownloadFromStream(InputStream, 'Leave Requests Report', '', '', FileName);
    end;

    local procedure HTML(Value: Text): Text
    begin
        exit(Value.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;'));
    end;

    local procedure CSV(Value: Text): Text
    var
        FirstCharacter: Text[1];
        LeadingWhitespace: Text;
        TabCharacter: Char;
        CRCharacter: Char;
        LFCharacter: Char;
    begin
        TabCharacter := 9;
        CRCharacter := 13;
        LFCharacter := 10;
        LeadingWhitespace := ' ' + Format(TabCharacter) + Format(CRCharacter) + Format(LFCharacter);
        FirstCharacter := CopyStr(DelChr(Value, '<', LeadingWhitespace), 1, 1);
        if FirstCharacter in ['=', '+', '-', '@'] then
            Value := '''' + Value;
        exit('"' + Value.Replace('"', '""') + '"');
    end;

    var
        ExportFormat: Option HTML,CSV;
        Output: Text;
        NewLine: Text;
        RequestCount: Integer;
        TotalDays: Integer;
}
