#requires -Version 7.5
BeforeAll {
    $libraryRoot = Split-Path -Parent $PSScriptRoot
    Import-Module (Join-Path $libraryRoot 'internal/Fragment.psm1')
    $repositoryRoot = Split-Path -Parent $libraryRoot
    $sourceDirectories = @(
        $libraryRoot
        (Join-Path $repositoryRoot 'certificates')
        (Join-Path $repositoryRoot 'scripts')
    )
    $sourceFiles = @(
        Get-ChildItem -LiteralPath $repositoryRoot -File
        foreach ($directory in $sourceDirectories) {
            if (Test-Path -LiteralPath $directory -PathType Container) {
                Get-ChildItem -LiteralPath $directory -Recurse -File
            }
        }
    )
    $scripts = @($sourceFiles | Where-Object { $_.Extension -in @('.ps1', '.psm1') })

    function Get-ArchitectureContext {
        param([Parameter(Mandatory)][string]$Text)
        ((($Text -replace '\s+', ' ') -replace "^\s+|\s+$", '') -replace '\s*([(),\[\]{}])\s*', '$1')
    }

    function New-ArchitectureViolation {
        param(
            [Parameter(Mandatory)][string]$RuleId,
            [Parameter(Mandatory)][string]$File,
            [Parameter(Mandatory)][string]$Operation,
            [Parameter(Mandatory)][string]$Context,
            [Parameter(Mandatory)][int]$Line
        )
        [pscustomobject]@{
            RuleId    = $RuleId
            File      = $File
            Operation = $Operation
            Context   = $Context
            Line      = $Line
        }
    }

    function Get-ArchitectureViolationIdentity {
        param([Parameter(Mandatory)]$Violation)
        "$($Violation.RuleId)|$($Violation.File)|$($Violation.Operation)|$($Violation.Context)"
    }

    function Get-ArchitectureViolationBag {
        param([Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Violations)
        $bag = [Collections.Generic.Dictionary[string, object]]::new([StringComparer]::Ordinal)
        foreach ($violation in $Violations) {
            $id = Get-ArchitectureViolationIdentity $violation
            if (-not $bag.ContainsKey($id)) {
                $bag[$id] = [pscustomobject]@{
                    Count      = 0
                    Occurrences = [Collections.Generic.List[object]]::new()
                }
            }
            $bucket = $bag[$id]
            $bucket.Count++
            $bucket.Occurrences.Add($violation)
        }
        $bag
    }

    function Compare-ArchitectureViolations {
        param(
            [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Current,
            [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Baseline
        )
        $currentBag = Get-ArchitectureViolationBag $Current
        $baselineBag = Get-ArchitectureViolationBag $Baseline
        $allIds = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
        foreach ($id in $currentBag.Keys) { $null = $allIds.Add($id) }
        foreach ($id in $baselineBag.Keys) { $null = $allIds.Add($id) }

        $new = [Collections.Generic.List[object]]::new()
        $debt = [Collections.Generic.List[object]]::new()
        $resolved = [Collections.Generic.List[object]]::new()
        foreach ($id in $allIds) {
            $currentCount = if ($currentBag.ContainsKey($id)) { $currentBag[$id].Count } else { 0 }
            $baselineCount = if ($baselineBag.ContainsKey($id)) { $baselineBag[$id].Count } else { 0 }
            $pair = [pscustomobject]@{
                Identity = $id
                CurrentCount = $currentCount
                BaselineCount = $baselineCount
                CurrentSample = if ($currentBag.ContainsKey($id)) { $currentBag[$id].Occurrences[0] } else { $null }
                BaselineSample = if ($baselineBag.ContainsKey($id)) { $baselineBag[$id].Occurrences[0] } else { $null }
            }
            if ($currentCount -gt $baselineCount) {
                $new.Add($pair)
            } elseif ($currentCount -lt $baselineCount) {
                $resolved.Add($pair)
            } else {
                $debt.Add($pair)
            }
        }
        [pscustomobject]@{
            New = @($new)
            Debt = @($debt)
            Resolved = @($resolved)
        }
    }

    function Read-ArchitectureBaseline {
        param([Parameter(Mandatory)][string]$Path)
        if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
            throw "ARCH004 baseline file not found: $Path"
        }
        try {
            $entries = @(Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json)
        } catch {
            throw "ARCH004 baseline is unreadable: $Path"
        }
        $required = @('RuleId', 'File', 'Operation', 'Context')
        foreach ($entry in $entries) {
            foreach ($field in $required) {
                if (-not $entry.PSObject.Properties.Name.Contains($field)) {
                    throw "ARCH004 baseline entry missing '$field': $Path"
                }
            }
        }
        $bag = Get-ArchitectureViolationBag @($entries)
        foreach ($id in $bag.Keys) {
            if ($bag[$id].Count -gt 1) {
                throw "ARCH004 baseline has duplicate identity '$id': $Path"
            }
        }
        @($entries)
    }

    function Format-ArchitectureViolation {
        param([Parameter(Mandatory)]$Violation)
        "$($Violation.File):$($Violation.Line): direct operation '$($Violation.Operation)' (context: $($Violation.Context))"
    }
}

Describe 'Workspace architecture' {
    It 'keeps native path operations inside filesystem path fragments' {
        $paths = Join-Path $libraryRoot 'internal/Fragments/FileSystem/Paths'
        $violations = foreach ($script in Get-ChildItem -LiteralPath $libraryRoot -Recurse -File -Include '*.ps1','*.psm1','*.psd1') {
            if ((Get-PathDifference $paths $script.FullName) -notmatch '^\.\.[\\/]') { continue }
            $tokens = $null
            $errors = $null
            $ast = [Management.Automation.Language.Parser]::ParseFile($script.FullName, [ref]$tokens, [ref]$errors)
            foreach ($usage in $ast.FindAll({
                param($n)
                $n -is [Management.Automation.Language.TypeExpressionAst] -and $n.TypeName.FullName -match '^(System\.)?IO\.Path$'
            }, $true)) {
                "$($script.FullName):$($usage.Extent.StartLineNumber)"
            }
        }
        $violations | Should -BeNullOrEmpty
    }

    It 'keeps direct filesystem operations inside filesystem fragments' {
        $roots = @(Get-ChildItem -LiteralPath $libraryRoot -Directory -Recurse -Filter Fragments |
            Where-Object { ((Get-PathDifference $libraryRoot $_.FullName) -split '[\\/]')[0] -ne 'tests' })
        $allowed = Join-Path $libraryRoot 'internal/Fragments/FileSystem'
        $violations = foreach ($script in Get-ChildItem -LiteralPath $roots.FullName -Recurse -File -Include '*.ps1','*.psm1') {
            if (-not (Get-PathDifference $allowed $script.FullName).StartsWith('..')) { continue }
            $tokens = $null
            $errors = $null
            $ast = [Management.Automation.Language.Parser]::ParseFile($script.FullName, [ref]$tokens, [ref]$errors)
            foreach ($node in $ast.FindAll({
                param($n)
                if ($n -is [Management.Automation.Language.CommandAst]) {
                    return ($n.GetCommandName() -split '\\')[-1] -in @(
                        'Get-ChildItem','Get-Item','Test-Path','Resolve-Path','New-Item','Remove-Item',
                        'Move-Item','Rename-Item','Copy-Item','Get-Content','Set-Content','Add-Content',
                        'Clear-Content','Out-File','Import-PowerShellDataFile')
                }
                if ($n -is [Management.Automation.Language.TypeExpressionAst]) {
                    return $n.TypeName.FullName -match '^(System\.)?IO\.(File|Directory|FileInfo|DirectoryInfo|FileStream|StreamReader|StreamWriter)$'
                }
                return $n -is [Management.Automation.Language.FileRedirectionAst]
            }, $true)) {
                "$($script.FullName):$($node.Extent.StartLineNumber): $($node.Extent.Text)"
            }
        }
        $violations | Should -BeNullOrEmpty
    }

    It 'reuses shared path comparers instead of inline platform branches' {
        $allowed = @(
            Join-Path $libraryRoot 'internal/Fragments/FileSystem/Paths/Get-PathComparer.ps1'
            Join-Path $libraryRoot 'internal/Fragments/FileSystem/Paths/Get-PathComparison.ps1'
        )
        $violations = @(
            foreach ($script in Get-ChildItem -LiteralPath $libraryRoot -Recurse -File -Include '*.ps1','*.psm1') {
                if ($script.FullName -in $allowed) { continue }
                $text = Get-Content -LiteralPath $script.FullName -Raw
                if ($text -match '\$comparer\s*=\s*if\s*\(\$IsWindows\)\s*\{\s*\[StringComparer\]::OrdinalIgnoreCase\s*\}\s*else\s*\{\s*\[StringComparer\]::Ordinal\s*\}') {
                    "$($script.FullName):inline comparer"
                }
                if ($text -match '\$comparison\s*=\s*if\s*\(\$IsWindows\)\s*\{\s*\[StringComparison\]::OrdinalIgnoreCase\s*\}\s*else\s*\{\s*\[StringComparison\]::Ordinal\s*\}') {
                    "$($script.FullName):inline comparison"
                }
            }
        )
        $violations | Should -BeNullOrEmpty
    }

    It 'ARCH004: feature operations compose fragments instead of implementing native operations' {
        # Public library scripts are checked; loaders, templates, tests and fragment
        # implementations are not feature entry points.
        $production = @(Get-ChildItem -LiteralPath $libraryRoot -Recurse -File -Filter '*.ps1' |
            Sort-Object FullName -CaseSensitive |
            ForEach-Object {
                $relative = Get-PathDifference $libraryRoot $_.FullName
                $parts = $relative -split '[\\/]'
                if ($parts[0] -notin @('tests', 'templates')) {
                    [pscustomobject]@{ File = $_; Relative = $relative; Parts = $parts }
                }
            })
        $fragments = @($production | Where-Object {
            $_.Parts -contains 'Fragments' -and $_.Parts -notcontains 'Private'
        })
        $features = @($production | Where-Object {
            $_.Parts -notcontains 'Internal' -and $_.Parts -notcontains 'Fragments'
        })
        $fragments.Count | Should -BeGreaterThan 0
        $features.Count | Should -BeGreaterThan 0

        # Other checked feature entry points may also be composed. Basic pipeline,
        # diagnostics, path assembly and module-loading commands are orchestration.
        $allowed = @(
            'Import-Module', 'Join-Path', 'Split-Path', 'Get-Location',
            'Push-Location', 'Pop-Location',
            'Where-Object', 'ForEach-Object', 'Select-Object', 'Sort-Object',
            'Group-Object', 'Measure-Object', 'Out-Null', 'Write-Output',
            'Write-Verbose', 'Write-Debug', 'Write-Warning', 'Write-Error',
            'Write-Information', 'Write-Progress'
            $fragments.File.BaseName
            $features.File.BaseName
        )

        $violations = @(foreach ($feature in $features) {
            $tokens = $null
            $errors = $null
            $ast = [Management.Automation.Language.Parser]::ParseFile(
                $feature.File.FullName, [ref]$tokens, [ref]$errors)
            foreach ($errorItem in $errors) {
                New-ArchitectureViolation -RuleId 'ARCH004' -File $feature.Relative -Operation 'parse error' `
                    -Context (Get-ArchitectureContext $errorItem.Message) -Line $errorItem.Extent.StartLineNumber
            }
            if ($errors.Count) { continue }

            $nodes = $ast.FindAll({
                param($node)
                $node -is [Management.Automation.Language.CommandAst] -or
                $node -is [Management.Automation.Language.TypeExpressionAst] -or
                $node -is [Management.Automation.Language.FileRedirectionAst]
            }, $true)

            foreach ($node in $nodes) {
                $operation = $null
                if ($node -is [Management.Automation.Language.CommandAst]) {
                    $command = $node.GetCommandName()
                    # Existing script-path compositions often use dynamic call
                    # expressions. This first rule cannot resolve those targets.
                    if (-not $command) { continue }
                    $name = ($command -split '\\')[-1]
                    if ($name -notin $allowed) { $operation = $command }
                } elseif ($node -is [Management.Automation.Language.TypeExpressionAst]) {
                    $type = $node.TypeName.FullName
                    if ($type -match '^(System\.)?(IO\.(File|Directory|FileInfo|DirectoryInfo|FileStream|StreamReader|StreamWriter|Path)|Diagnostics\.Process|Text\.RegularExpressions\.Regex|Text\.Json\.(JsonDocument|JsonSerializer)|Xml\.Linq\.XDocument)$' -or
                        $type -eq 'regex') {
                        $operation = "[$type]"
                    }
                } else {
                    $operation = 'File redirection'
                }
                if ($null -ne $operation) {
                    New-ArchitectureViolation -RuleId 'ARCH004' -File $feature.Relative -Operation $operation `
                        -Context (Get-ArchitectureContext $node.Extent.Text) -Line $node.Extent.StartLineNumber
                }
            }
        })
        $useBaseline = $env:ARCH004_BASELINE -eq '1'
        if (-not $useBaseline) {
            $violations.Count | Should -Be 0 -Because (
                "ARCH004 requires feature operations to use fragments:`n" +
                (($violations | ForEach-Object { Format-ArchitectureViolation $_ }) -join [Environment]::NewLine))
            return
        }

        $defaultBaseline = Join-Path $PSScriptRoot 'Architecture.ARCH004.baseline.json'
        $baselinePath = if ($env:ARCH004_BASELINE_PATH) { $env:ARCH004_BASELINE_PATH } else { $defaultBaseline }
        $baseline = Read-ArchitectureBaseline $baselinePath
        $comparison = Compare-ArchitectureViolations -Current $violations -Baseline $baseline
        if ($comparison.Resolved.Count -gt 0) {
            Write-Verbose ("ARCH004 resolved violations:`n" + (($comparison.Resolved |
                    ForEach-Object { "$($_.BaselineSample.File): '$($_.BaselineSample.Operation)' (context: $($_.BaselineSample.Context)) x$($_.BaselineCount - $_.CurrentCount)" }) -join [Environment]::NewLine))
        }
        if ($comparison.Debt.Count -gt 0) {
            Write-Verbose ("ARCH004 registered debt:`n" + (($comparison.Debt |
                    ForEach-Object { "$($_.CurrentSample.File): '$($_.CurrentSample.Operation)' (context: $($_.CurrentSample.Context)) x$($_.CurrentCount)" }) -join [Environment]::NewLine))
        }
        $comparison.New.Count | Should -Be 0 -Because (
            "ARCH004 new violations are not allowed:`n" +
            (($comparison.New | ForEach-Object {
                        $sample = $_.CurrentSample
                        "$($sample.File):$($sample.Line): direct operation '$($sample.Operation)' (context: $($sample.Context)) x$($_.CurrentCount - $_.BaselineCount)"
                    }) -join [Environment]::NewLine))
    }

    It 'ARCH004 baseline unit: empty baseline and no violations passes' {
        $comparison = Compare-ArchitectureViolations -Current @() -Baseline @()
        $comparison.New.Count | Should -Be 0
        $comparison.Debt.Count | Should -Be 0
        $comparison.Resolved.Count | Should -Be 0
    }

    It 'ARCH004 baseline unit: empty baseline with violations fails as new' {
        $violation = New-ArchitectureViolation -RuleId 'ARCH004' -File 'a.ps1' -Operation 'Get-Date' -Context 'Get-Date' -Line 1
        $comparison = Compare-ArchitectureViolations -Current @($violation) -Baseline @()
        $comparison.New.Count | Should -Be 1
        $comparison.Debt.Count | Should -Be 0
        $comparison.Resolved.Count | Should -Be 0
    }

    It 'ARCH004 baseline unit: registered violation is tracked as debt' {
        $baseline = @(New-ArchitectureViolation -RuleId 'ARCH004' -File 'a.ps1' -Operation 'Get-Date' -Context 'Get-Date' -Line 9)
        $current = @(New-ArchitectureViolation -RuleId 'ARCH004' -File 'a.ps1' -Operation 'Get-Date' -Context 'Get-Date' -Line 42)
        $comparison = Compare-ArchitectureViolations -Current $current -Baseline $baseline
        $comparison.New.Count | Should -Be 0
        $comparison.Debt.Count | Should -Be 1
        $comparison.Resolved.Count | Should -Be 0
    }

    It 'ARCH004 baseline unit: new violation fails even with existing debt' {
        $baseline = @(New-ArchitectureViolation -RuleId 'ARCH004' -File 'a.ps1' -Operation 'Get-Date' -Context 'Get-Date' -Line 1)
        $current = @(
            New-ArchitectureViolation -RuleId 'ARCH004' -File 'a.ps1' -Operation 'Get-Date' -Context 'Get-Date' -Line 2
            New-ArchitectureViolation -RuleId 'ARCH004' -File 'b.ps1' -Operation 'Get-Item' -Context 'Get-Item' -Line 3
        )
        $comparison = Compare-ArchitectureViolations -Current $current -Baseline $baseline
        $comparison.New.Count | Should -Be 1
        $comparison.Debt.Count | Should -Be 1
        $comparison.Resolved.Count | Should -Be 0
    }

    It 'ARCH004 baseline unit: one removed and one introduced fails and reports resolved' {
        $baseline = @(New-ArchitectureViolation -RuleId 'ARCH004' -File 'old.ps1' -Operation 'Get-Date' -Context 'Get-Date' -Line 1)
        $current = @(New-ArchitectureViolation -RuleId 'ARCH004' -File 'new.ps1' -Operation 'Get-Item' -Context 'Get-Item' -Line 1)
        $comparison = Compare-ArchitectureViolations -Current $current -Baseline $baseline
        $comparison.New.Count | Should -Be 1
        $comparison.Debt.Count | Should -Be 0
        $comparison.Resolved.Count | Should -Be 1
    }

    It 'ARCH004 baseline unit: identical identity on another line remains existing debt' {
        $baseline = @(New-ArchitectureViolation -RuleId 'ARCH004' -File 'a.ps1' -Operation 'Get-Date' -Context 'Get-Date' -Line 10)
        $current = @(New-ArchitectureViolation -RuleId 'ARCH004' -File 'a.ps1' -Operation 'Get-Date' -Context 'Get-Date' -Line 90)
        $comparison = Compare-ArchitectureViolations -Current $current -Baseline $baseline
        $comparison.New.Count | Should -Be 0
        $comparison.Debt.Count | Should -Be 1
        $comparison.Resolved.Count | Should -Be 0
    }

    It 'ARCH004 baseline unit: duplicate identical occurrence is new multiplicity and fails' {
        $baseline = @(New-ArchitectureViolation -RuleId 'ARCH004' -File 'a.ps1' -Operation 'Get-Date' -Context 'Get-Date' -Line 1)
        $current = @(
            New-ArchitectureViolation -RuleId 'ARCH004' -File 'a.ps1' -Operation 'Get-Date' -Context 'Get-Date' -Line 1
            New-ArchitectureViolation -RuleId 'ARCH004' -File 'a.ps1' -Operation 'Get-Date' -Context 'Get-Date' -Line 2
        )
        $comparison = Compare-ArchitectureViolations -Current $current -Baseline $baseline
        $comparison.New.Count | Should -Be 1
        $comparison.New[0].CurrentCount | Should -Be 2
        $comparison.New[0].BaselineCount | Should -Be 1
    }

    It 'ARCH004 baseline unit: disappearing registered violation is resolved debt' {
        $baseline = @(New-ArchitectureViolation -RuleId 'ARCH004' -File 'a.ps1' -Operation 'Get-Date' -Context 'Get-Date' -Line 1)
        $comparison = Compare-ArchitectureViolations -Current @() -Baseline $baseline
        $comparison.New.Count | Should -Be 0
        $comparison.Debt.Count | Should -Be 0
        $comparison.Resolved.Count | Should -Be 1
    }

    It 'ARCH004 baseline unit: invalid or unreadable baseline fails' {
        $path = Join-Path $TestDrive 'bad-baseline.json'
        Set-Content -LiteralPath $path -Value '{ this is not json }'
        { Read-ArchitectureBaseline $path } | Should -Throw '*unreadable*'
        Set-Content -LiteralPath $path -Value '[{"RuleId":"ARCH004","File":"a.ps1"}]'
        { Read-ArchitectureBaseline $path } | Should -Throw '*missing*'
    }

    It 'keeps test scripts under directories matching their source owners' {
        $testRoot = Join-Path $libraryRoot 'tests'
        $misplaced = foreach ($suite in Get-ChildItem -LiteralPath $testRoot -Recurse -File -Filter '*.ps1') {
            $relative = Get-PathDifference $testRoot $suite.DirectoryName
            if ($relative -eq '.') {
                if ($suite.Name -ne 'Architecture.Tests.ps1') { $suite.FullName }
            } elseif (-not [IO.Directory]::Exists((Join-Path $libraryRoot $relative))) {
                $suite.FullName
            }
        }
        $misplaced | Should -BeNullOrEmpty
    }

    It 'has the canonical library and test entry points' {
        foreach ($relative in @('Composer.ps1', 'Test-Library.ps1', 'library/internal/Fragment.psm1',
                'library/tests/Architecture.Tests.ps1', 'library/tests/node/Npm.Tests.ps1')) {
            Test-Path -LiteralPath (Join-Path $repositoryRoot $relative) -PathType Leaf | Should -BeTrue -Because $relative
        }
        $scripts.Count | Should -BeGreaterThan 0
    }

    It 'documents every script and module in its designated guide directory' {
        $violations = @(
            foreach ($script in $scripts) {
                $parts = (Get-PathDifference $repositoryRoot $script.FullName) -split '[\\/]'
                $directory = $script.DirectoryName
                if ($parts[0] -eq 'library') {
                    if (Test-Path -LiteralPath (Join-Path $directory "README-$($script.BaseName).md")) {
                        "Misplaced guide beside script: $($script.FullName)"
                    }
                    $directory = Join-Path $directory 'documentation'
                }
                $guide = Join-Path $directory "README-$($script.BaseName).md"
                if (-not (Test-Path -LiteralPath $guide -PathType Leaf)) {
                    "Missing guide: $guide"
                    continue
                }
                $text = [IO.File]::ReadAllText($guide)
                foreach ($heading in @('Description', 'Samples')) {
                    if ($text -cnotmatch "(?m)^## $heading[\t ]*\r?$") {
                        "Missing heading '$heading': $guide"
                    }
                }
            }
        )
        $violations.Count | Should -Be 0 -Because ("documentation violations: " + ($violations -join '; '))
    }

    It 'resolves literal Join-Path PSScriptRoot references in source' {
        $violations = @(
            foreach ($script in $scripts) {
                $tokens = $null
                $parseErrors = $null
                $ast = [System.Management.Automation.Language.Parser]::ParseFile(
                    $script.FullName, [ref]$tokens, [ref]$parseErrors)
                if ($parseErrors.Count) {
                    "Parse failure: $($script.FullName)"
                    continue
                }
                $commands = $ast.FindAll({
                    param($node)
                    $node -is [System.Management.Automation.Language.CommandAst] -and
                        $node.GetCommandName() -eq 'Join-Path' -and
                        $node.CommandElements.Count -eq 3 -and
                        $node.CommandElements[1] -is [System.Management.Automation.Language.VariableExpressionAst] -and
                        $node.CommandElements[1].VariablePath.UserPath -eq 'PSScriptRoot' -and
                        $node.CommandElements[2] -is [System.Management.Automation.Language.StringConstantExpressionAst]
                }, $true)
                foreach ($command in $commands) {
                    $relative = $command.CommandElements[2].Value
                    $target = Join-Path $script.DirectoryName $relative
                    if (-not (Test-Path -LiteralPath $target)) {
                        "$($script.FullName):$($command.Extent.StartLineNumber) -> $target"
                    }
                }
            }
        )
        $violations.Count | Should -Be 0 -Because ("unresolved source paths: " + ($violations -join '; '))
    }

    It 'resolves local Markdown links in maintained documentation' {
        $documents = @(
            $sourceFiles | Where-Object {
                $_.Extension -eq '.md' -and $_.Name -ne 'AGENTS_BAC.md'
            }
            foreach ($directory in @('.agent', 'documentation')) {
                $path = Join-Path $repositoryRoot $directory
                if (Test-Path -LiteralPath $path -PathType Container) {
                    Get-ChildItem -LiteralPath $path -Recurse -File -Filter '*.md'
                }
            }
        )
        $violations = @(
            foreach ($document in $documents) {
                $text = [IO.File]::ReadAllText($document.FullName)
                foreach ($match in [regex]::Matches($text, '\]\(([^)]+)\)')) {
                    $target = ($match.Groups[1].Value -split '#', 2)[0]
                    if (-not $target -or $target -match '^[a-zA-Z][a-zA-Z0-9+.-]*:' -or
                        $target.StartsWith('//')) {
                        continue
                    }
                    $path = Join-Path $document.DirectoryName ([uri]::UnescapeDataString($target))
                    if (-not (Test-Path -LiteralPath $path)) {
                        "$($document.FullName) -> $target"
                    }
                }
            }
        )
        $violations.Count | Should -Be 0 -Because ("broken documentation links: " + ($violations -join '; '))
    }

    It 'does not contain byte-identical script implementations' {
        $duplicates = @(
            $scripts |
                ForEach-Object { Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256 } |
                Group-Object Hash |
                Where-Object Count -gt 1 |
                ForEach-Object { $_.Group.Path -join ', ' }
        )
        $duplicates.Count | Should -Be 0 -Because ("duplicate scripts: " + ($duplicates -join '; '))
    }

    It 'loads exactly the non-private internal fragment functions' {
        $modulePath = Join-Path $libraryRoot 'internal/Fragment.psm1'
        $fragmentRoot = Join-Path $libraryRoot 'internal/Fragments'
        $expected = @(
            Get-ChildItem -LiteralPath $fragmentRoot -Recurse -File -Filter '*.ps1' |
                Where-Object {
                    ((Get-PathDifference $fragmentRoot $_.FullName) -split '[\\/]') -notcontains 'Private'
                } |
                Select-Object -ExpandProperty BaseName |
                Sort-Object -CaseSensitive
        )
        $expected.Count | Should -BeGreaterThan 0
        $module = Import-Module -Name $modulePath -PassThru -DisableNameChecking -Scope Local -ErrorAction Stop
        $actual = @($module.ExportedFunctions.Keys | Sort-Object -CaseSensitive)
        ($actual -join ',') | Should -BeExactly ($expected -join ',')
    }

    It 'contains valid JSON object templates' {
        $templates = @(Get-ChildItem -LiteralPath (Join-Path $libraryRoot 'templates') -Recurse -File -Filter '*.json')
        $templates.Count | Should -BeGreaterThan 0
        foreach ($template in $templates) {
            $document = [System.Text.Json.JsonDocument]::Parse(
                [IO.File]::ReadAllText($template.FullName),
                [System.Text.Json.JsonDocumentOptions]::new())
            try {
                $document.RootElement.ValueKind | Should -Be ([System.Text.Json.JsonValueKind]::Object) -Because $template.FullName
            } finally {
                $document.Dispose()
            }
        }
    }

    It 'exposes the same concat behavior through the compatibility entry point' {
        $fixture = Join-Path $TestDrive 'concat'
        $null = New-Item -ItemType Directory -Path $fixture
        [IO.File]::WriteAllText((Join-Path $fixture 'source.txt'), 'fixture')
        $first = Join-Path $TestDrive 'canonical.txt'
        $second = Join-Path $TestDrive 'compatibility.txt'
        Push-Location -LiteralPath $fixture
        try {
            $null = & (Join-Path $repositoryRoot 'concat.ps1') -OutputPath $first
            $null = & (Join-Path $repositoryRoot 'scripts/concat.ps1') -OutputPath $second
        } finally {
            Pop-Location
        }
        [IO.File]::ReadAllText($first) | Should -BeExactly ([IO.File]::ReadAllText($second))
    }
}
