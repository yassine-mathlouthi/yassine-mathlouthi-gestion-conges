namespace LeaveManagement.Tests;

codeunit 50141 "Leave Test Runner"
{
    Subtype = TestRunner;
    TestIsolation = Function;

    trigger OnRun()
    begin
        Codeunit.Run(Codeunit::"Leave Workflow Tests");
        if FailedTests > 0 then
            Error('%1 tests failed. %2', FailedTests, Failures);
    end;

    trigger OnBeforeTestRun(CodeunitId: Integer; CodeunitName: Text; FunctionName: Text; Permissions: TestPermissions): Boolean
    begin
        exit(true);
    end;

    trigger OnAfterTestRun(CodeunitId: Integer; CodeunitName: Text; FunctionName: Text; Permissions: TestPermissions; Success: Boolean)
    begin
        if not Success then begin
            FailedTests += 1;
            Failures += FunctionName + ': ' + GetLastErrorText() + '; ';
        end;
    end;

    var
        FailedTests: Integer;
        Failures: Text;
}
