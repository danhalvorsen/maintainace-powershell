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
