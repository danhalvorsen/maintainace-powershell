function Set-DotNetRelocationPlan {
    [CmdletBinding(SupportsShouldProcess)]
    param([Parameter(Mandatory)][object[]]$Plan)

    if (-not $PSCmdlet.ShouldProcess(($Plan.Path -join ', '), ($Plan.Changes -join [Environment]::NewLine))) { return }
    foreach ($item in $Plan) {
        if ([IO.File]::ReadAllText($item.Path) -cne $item.Original) { throw "File changed since planning: $($item.Path)" }
    }
    foreach ($item in $Plan) {
        $stage = Join-Path ([IO.Path]::GetDirectoryName($item.Path)) ([guid]::NewGuid().ToString() + '.tmp')
        try {
            [IO.File]::WriteAllText($stage,$item.Updated,$item.Encoding)
            [IO.File]::Replace($stage,$item.Path,[NullString]::Value)
        } finally { [IO.File]::Delete($stage) }
        $item.Path
    }
}
