#requires -Version 7.5
BeforeAll {
    $root = Join-Path $PSScriptRoot '../../..'
    Import-Module (Join-Path $root 'internal/Fragment.psm1')
    $export = Join-Path $root 'dotnet/Database/Export-SqlDatabaseSchema.ps1'
    $exportBacpac = Join-Path $root 'dotnet/Database/Export-SqlDatabaseBacpac.ps1'
    $importBacpac = Join-Path $root 'dotnet/Database/Import-SqlDatabaseBacpac.ps1'
}

Describe 'SQL Server BACPAC transfer' {
    BeforeEach {
        Mock Import-Module {} -ParameterFilter { $Name -like '*Fragment.psm1' }
        Mock Invoke-NativeCommand {
            if ($Arguments -contains '/Action:Export') {
                $target = ($Arguments -like '/TargetFile:*').Substring(12)
                [IO.File]::WriteAllText($target, 'fixture')
            }
            'Tool progress'
        }
    }

    It 'exports all table data by default and pipes the file into a targeted import' {
        $path = Join-Path $TestDrive 'all data.bacpac'
        $records = @(& $exportBacpac -ServerName original -DatabaseName source -TargetPath $path |
            & $importBacpac -ServerName localhost -DatabaseName copy -Confirm:$false)
        $records.Count | Should -Be 1
        $records[0].SourcePath | Should -Be $path
        $records[0].DatabaseName | Should -Be 'copy'
        Should -Invoke Invoke-NativeCommand -Exactly -Times 1 -ParameterFilter {
            $Command -eq 'sqlpackage' -and $Arguments -contains '/Action:Export' -and
            $Arguments -contains '/OverwriteFiles:False' -and -not ($Arguments -like '/p:TableData=*')
        }
        Should -Invoke Invoke-NativeCommand -Exactly -Times 1 -ParameterFilter {
            $Arguments -contains '/Action:Import' -and $Arguments -contains "/SourceFile:$path" -and
            $Arguments -contains '/TargetServerName:localhost' -and $Arguments -contains '/TargetDatabaseName:copy'
        }
    }

    It 'sends each selected table as a separate property' {
        $path = Join-Path $TestDrive 'selected.bacpac'
        & $exportBacpac -ServerName original -DatabaseName source -TargetPath $path -TableData 'dbo.Employee','[hr].[Department Details]' | Should -Be $path
        Should -Invoke Invoke-NativeCommand -Exactly -Times 1 -ParameterFilter {
            $Arguments -contains '/SourceServerName:original' -and $Arguments -contains '/SourceDatabaseName:source' -and
            $Arguments -contains '/p:TableData=dbo.Employee' -and $Arguments -contains '/p:TableData=[hr].[Department Details]'
        }
    }

    It 'makes no calls for preview, overwrite, or an explicitly empty table selection' {
        $path = Join-Path $TestDrive 'preview.bacpac'
        $source = @{ ServerName = 'original'; DatabaseName = 'source'; TargetPath = $path }
        & $exportBacpac @source -WhatIf | Should -BeNullOrEmpty
        { & $exportBacpac @source -TableData @() } | Should -Throw
        Test-Path -LiteralPath $path | Should -BeFalse
        [IO.File]::WriteAllText($path, 'existing')
        { & $exportBacpac @source } | Should -Throw '*already exists*'
        & $importBacpac -ServerName localhost -DatabaseName copy -SourcePath $path -WhatIf | Should -BeNullOrEmpty
        Should -Invoke Invoke-NativeCommand -Times 0 -Exactly
    }
}

Describe 'SQL Server schema extraction' {
    BeforeEach {
        Mock Import-Module {} -ParameterFilter { $Name -like '*Fragment.psm1' }
        Mock Invoke-NativeCommand {
            $Command | Should -Be sqlpackage
            $Arguments | Should -Contain '/SourceServerName:test instance'
            $Arguments | Should -Contain '/SourceDatabaseName:test db'
            $Arguments | Should -Contain '/Action:Extract'
            $Arguments | Should -Contain '/p:ExtractAllTableData=False'
            $Arguments | Should -Contain '/OverwriteFiles:False'
            $target = ($Arguments -like '/TargetFile:*').Substring(12)
            if ($Arguments -contains '/p:ExtractTarget=File') { [IO.File]::WriteAllText($target, 'CREATE SCHEMA example;') }
            elseif ($Arguments -contains '/p:ExtractTarget=SchemaObjectType') { $null = [IO.Directory]::CreateDirectory($target) }
            else { throw 'Unexpected extraction mode' }
            'Tool progress'
        }
    }

    It 'passes schema-only arguments and emits only the absolute destination' -ForEach @(
        @{ Name = 'folder output'; Options = @{} }, @{ Name = 'file output.sql'; Options = @{ ExtractTarget = 'File' } }
    ) {
        $path = Join-Path $TestDrive $Name
        @($path | & $export -ServerName 'test instance' -DatabaseName 'test db' @Options) | Should -Be @($path)
        Test-Path -LiteralPath $path | Should -BeTrue
    }

    It 'does not invoke SqlPackage on preview or for an existing destination' {
        $path = Join-Path $TestDrive 'reserved.sql'
        & $export -ServerName test -DatabaseName test -TargetPath $path -ExtractTarget File -WhatIf | Should -BeNullOrEmpty
        Test-Path -LiteralPath $path | Should -BeFalse
        [IO.File]::WriteAllText($path, 'existing')
        { & $export -ServerName test -DatabaseName test -TargetPath $path -ExtractTarget File } | Should -Throw '*already exists*'
        Should -Invoke Invoke-NativeCommand -Times 0 -Exactly
    }
}
