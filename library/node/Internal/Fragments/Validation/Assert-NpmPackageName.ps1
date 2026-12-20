function Assert-NpmPackageName {
    param([Parameter(Mandatory)][string]$Name)
    if ($Name.Length -gt 214 -or $Name -cnotmatch '^(?:@[a-z0-9][a-z0-9._-]*/)?[a-z0-9][a-z0-9._-]*$' -or
        $Name -in @('node_modules', 'favicon.ico')) { throw "Invalid npm package name: $Name" }
}
