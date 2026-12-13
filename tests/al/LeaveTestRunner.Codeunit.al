namespace LeaveManagement.Tests;

codeunit 50141 "Leave Test Runner"
{
    Subtype = TestRunner;
    TestIsolation = Function;

    trigger OnRun()
    begin
        FailedTests := 0;
        ExecutedTests := 0;
        Clear(Failures);
        ClearLastError();
        Codeunit.Run(Codeunit::"Leave Workflow Tests");
        if FailedTests > 0 then
            Error('%1 tests failed. %2', FailedTests, Failures);
        if ExecutedTests <> 12 then
            Error('Expected 12 test functions, but %1 were executed.', ExecutedTests);
    end;

    trigger OnBeforeTestRun(CodeunitId: Integer; CodeunitName: Text; FunctionName: Text; Permissions: TestPermissions): Boolean
    begin
        ClearLastError();
        exit(true);
    end;

    trigger OnAfterTestRun(CodeunitId: Integer; CodeunitName: Text; FunctionName: Text; Permissions: TestPermissions; Success: Boolean)
    begin
        // Empty FunctionName is the aggregate callback, not a second test.
        if FunctionName = '' then begin
            if (not Success) and (FailedTests = 0) then begin
                FailedTests += 1;
                Failures += CodeunitName + ' initialization/finalization failed: ' + GetLastErrorText() + '; ';
            end;
            ClearLastError();
            exit;
        end;
        if FunctionName = 'OnRun' then begin
            ClearLastError();
            exit;
        end;
        ExecutedTests += 1;
        if not Success then begin
            FailedTests += 1;
            Failures += FunctionName + ': ' + GetLastErrorText() + '; ';
        end;
        ClearLastError();
    end;

    var
        FailedTests: Integer;
        ExecutedTests: Integer;
        Failures: Text;
}
