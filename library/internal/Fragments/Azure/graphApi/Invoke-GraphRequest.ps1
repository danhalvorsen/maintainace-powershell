function Invoke-GraphRequest {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory)][ValidateScript({ $_ -ne [guid]::Empty })][guid]$TenantId,
        [Parameter(Mandatory)][ValidateNotNullOrWhiteSpace()][string]$Operation,
        [ValidateNotNull()][hashtable]$Ids = @{},
        [ValidateNotNull()][hashtable]$Body,
        [ValidateNotNull()][psobject]$Checkpoint
    )

    $ErrorActionPreference = 'Stop'
    $request = Resolve-GraphOperation -Operation $Operation -Ids $Ids -Body $Body
    $uri = $request.Uri
    if ($PSBoundParameters.ContainsKey('Checkpoint')) {
        if ($request.Result -ne 'Delta' -or $Checkpoint.Operation -ne $Operation -or
            [string]$Checkpoint.TenantId -ne $TenantId.ToString()) {
            throw 'Delta checkpoint does not match the requested operation and tenant.'
        }
        $uri = Assert-GraphContinuation -Link $Checkpoint.DeltaLink -Endpoint $request.Uri
    }
    if ($request.Method -ne 'GET' -and -not $PSCmdlet.ShouldProcess("tenant $TenantId; $uri", "$Operation ($($request.Method))")) {
        return
    }
    $context = Get-MgContext -ErrorAction Stop
    if ([string]$context.TenantId -ne $TenantId.ToString() -or $context.Environment -ne 'Global') {
        throw 'A Microsoft Graph Global session for the requested tenant is required.'
    }
    $arguments = @{ Method=$request.Method; OutputType='Hashtable'; ErrorAction='Stop'; Verbose=$false; Debug=$false }
    if ($null -ne $request.Body) {
        $arguments.Body = ConvertTo-Json -InputObject $request.Body -Depth 100 -Compress -WarningAction Stop
        $arguments.ContentType = 'application/json'
    }
    $items = [Collections.Generic.List[object]]::new()
    $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    do {
        if (-not $seen.Add($uri)) { throw 'Graph returned a repeated continuation link.' }
        $page = Invoke-MgGraphRequest -Uri $uri @arguments
        if ($request.Result -eq 'None') { return }
        if ($page -isnot [Collections.IDictionary]) { throw "Invalid Graph response for $Operation." }
        if ($request.Result -eq 'Object') { return $page }
        if ($page.value -isnot [Collections.IList]) { throw "Missing collection in Graph response for $Operation." }
        foreach ($item in $page.value) { $items.Add($item) }
        $uri = if ($page.Contains('@odata.nextLink')) {
            Assert-GraphContinuation -Link $page['@odata.nextLink'] -Endpoint $request.Uri
        }
    } while ($uri)
    if ($request.Result -eq 'Delta') {
        $deltaLink = Assert-GraphContinuation -Link $page['@odata.deltaLink'] -Endpoint $request.Uri
        return [pscustomobject]@{
            Items = $items.ToArray()
            Checkpoint = [pscustomobject]@{TenantId=$TenantId; Operation=$Operation; DeltaLink=$deltaLink}
        }
    }
    $items.ToArray()
}
