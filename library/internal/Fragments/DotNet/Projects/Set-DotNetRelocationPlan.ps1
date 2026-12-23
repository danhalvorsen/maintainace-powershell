function Set-DotNetRelocationPlan {
    [CmdletBinding(SupportsShouldProcess)]
    param([Parameter(Mandatory)][object[]]$Plan)

    if (-not $PSCmdlet.ShouldProcess(($Plan.Path -join ', '), ($Plan.Changes -join [Environment]::NewLine))) { return }
    foreach ($item in $Plan) {
        $file = Read-TextFile $item.Path
        if (-not [string]::Equals($file.Text, $item.Original, [StringComparison]::Ordinal) -or
            $file.Encoding.CodePage -ne $item.Encoding.CodePage -or
            [Convert]::ToHexString($file.Encoding.GetPreamble()) -cne [Convert]::ToHexString($item.Encoding.GetPreamble())) {
            throw "File changed since planning: $($item.Path)"
        }
    }
    foreach ($item in $Plan) {
        Write-TextFile -Path $item.Path -Text $item.Updated -Encoding $item.Encoding -Mode ReplaceExisting -Confirm:$false
        $item.Path
    }
}
