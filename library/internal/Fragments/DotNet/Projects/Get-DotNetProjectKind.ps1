function Get-DotNetProjectKind {
    [CmdletBinding()]
    param([Parameter(Mandatory)]$Evaluation)

    $props = $Evaluation.Properties
    if ($props.IsTestProject -eq 'true' -or $props.IsTestingPlatformApplication -eq 'true' -or
        (-not $props.IsTestProject -and $Evaluation.Items.PackageReference.Identity -contains 'Microsoft.NET.Test.Sdk')) { return 'Test' }
    if ($props.OutputType -eq 'Library') { return 'Library' }
    if ($props.OutputType -eq 'Exe' -and $props.UsingMicrosoftNETSdkWeb -ne 'true') { return 'Console' }
    if ($props.OutputType -in 'Exe','WinExe') { return 'Executable' }
    'Other'
}
