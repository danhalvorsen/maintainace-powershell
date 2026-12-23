#requires -Version 7.5
# Fragment module loader: capability-based discovery

$ErrorActionPreference = 'Stop'
$fragmentRoot = Join-Path $PSScriptRoot 'Fragments'

if (-not [IO.Directory]::Exists($fragmentRoot)) {
    throw "Fragment directory not found: $fragmentRoot"
}

$files = @(Get-ChildItem -LiteralPath $fragmentRoot -File -Filter '*.ps1' -Recurse |
    Sort-Object FullName -CaseSensitive)

if ($files.Count -eq 0) { throw "No fragment functions found: $fragmentRoot" }

$names = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
$publicNames = [Collections.Generic.List[string]]::new()

# Validate the entire set before loading any fragment.
foreach ($file in $files) {
    $tokens = $null
    $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile(
        $file.FullName, [ref]$tokens, [ref]$errors)

    if ($errors.Count -gt 0) {
        throw "Invalid fragment $($file.FullName): $($errors -join '; ')"
    }

    $statements = @($ast.EndBlock.Statements)
    if ($null -ne $ast.ParamBlock -or $null -ne $ast.BeginBlock -or
        $null -ne $ast.ProcessBlock -or $null -ne $ast.DynamicParamBlock -or
        $null -ne $ast.CleanBlock -or $ast.UsingStatements.Count -gt 0 -or
        $ast.EndBlock.Traps.Count -gt 0 -or
        $statements.Count -ne 1 -or
        $statements[0] -isnot [System.Management.Automation.Language.FunctionDefinitionAst]) {
        throw "Expected exactly one function declaration: $($file.FullName)"
    }

    $name = $statements[0].Name
    if ($name -cne $file.BaseName) {
        throw "Function name must match filename: $($file.FullName)"
    }
    if (-not $names.Add($name)) { throw "Duplicate fragment function: $name" }
}

foreach ($file in $files) {
    . $file.FullName
}

foreach ($file in $files) {
    $relativePath = Get-PathDifference $fragmentRoot $file.FullName
    if ((Split-PortablePath $relativePath -SkipEmpty) -notcontains 'Private') {
        $publicNames.Add($file.BaseName)
    }
}

Export-ModuleMember -Function ($publicNames.ToArray())
