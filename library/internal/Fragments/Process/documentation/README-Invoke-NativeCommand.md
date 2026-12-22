# Invoke-NativeCommand.ps1

## Description

Defines the exported native-command adapter. Finds an application, invokes it with a string argument array, captures stdout and throws when its exit code is nonzero. It does not merge diagnostic messages into successful results. Only the caller decides whether output is data or verbose diagnostics.

## Samples

Use `-Raw` for a single UTF-8 stdout string preserving embedded newlines and NUL separators; stderr remains diagnostic output. Without it, stdout is returned as lines as before.

Run samples from the library root. Replace example paths with your own.

### Query the installed .NET SDK

```powershell
Import-Module .\internal\Fragment.psm1 -Verbose:$false
Invoke-NativeCommand -Command dotnet -Arguments @("--version")
```
