#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../../internal/Fragment.psm1')
}

Describe 'Project relocation fragments' {
    It 'repairs a project reference to a sibling and preserves its slash convention' {
        $root = New-Folder (Join-Path $TestDrive '[moved projects]')
        $appDir = New-Folder (Join-Path $root 'App')
        $libDir = New-Folder (Join-Path $root 'Shared Lib')
        $null = New-File (Join-Path $libDir 'Lib.csproj') -Content '<Project/>'
        $app = New-File (Join-Path $appDir 'App.csproj') -Content '<Project><ItemGroup><ProjectReference Include="..\Old\Lib.csproj"/></ItemGroup></Project>'
        $solution = New-File (Join-Path $root 'Example.slnx') -Content '<Solution><Project Path="App/App.csproj"/><Project Path="Old/Lib.csproj"/></Solution>'
        $plan = @(Get-DotNetRelocationPlan $solution $root)
        Set-DotNetRelocationPlan $plan -Confirm:$false
        (Read-TextFile $app).Text | Should -Match ([regex]::Escape('Include="..\Shared Lib\Lib.csproj"'))
        (Read-TextFile $solution).Text | Should -Match ([regex]::Escape('Path="Shared Lib/Lib.csproj"'))
    }

    It 'matches supplied filenames without reading or verifying files' {
        InModuleScope Fragment {
            $index = @{ 'A.csproj' = @('not-on-disk/A.csproj') }
            Resolve-RelocationMatch 'old/A.csproj' $index | Should -Be 'not-on-disk/A.csproj'
            Resolve-RelocationMatch 'old/B.csproj' $index | Should -BeNullOrEmpty
        }
    }

    It 'rejects encoding-only and BOM-only edits before replacing any planned file' {
        $root = New-Folder (Join-Path $TestDrive 'stale')
        $null = New-File (Join-Path $root 'Lib.csproj') -Content '<Project/>'
        $app = New-File (Join-Path $root 'App.csproj') -Content '<Project><ItemGroup><ProjectReference Include="old/Lib.csproj"/></ItemGroup></Project>'
        $solution = New-File (Join-Path $root 'Stale.slnx') -Content '<Solution><Project Path="old/App.csproj"/></Solution>'
        $plan = @(Get-DotNetRelocationPlan $solution $root)
        $plan.Count | Should -Be 2
        foreach ($encoding in [Text.Encoding]::Unicode, [Text.UTF8Encoding]::new($true)) {
            Write-TextFile $app $plan[1].Original -Mode ReplaceExisting -Encoding $encoding
            { Set-DotNetRelocationPlan $plan -Confirm:$false } | Should -Throw '*File changed since planning*'
            (Read-TextFile $solution).Text | Should -BeExactly $plan[0].Original
            (Read-TextFile $app).Text | Should -BeExactly $plan[1].Original
        }
    }

    It 'fetches the tree once for multiple missing members and not at all for a healthy solution' {
        $root = New-Folder (Join-Path $TestDrive 'inventory')
        $a = New-File (Join-Path $root 'A.csproj') -Content '<Project/>'
        $b = New-File (Join-Path $root 'B.csproj') -Content '<Project/>'
        $solution = New-File (Join-Path $root 'Moved.slnx') -Content '<Solution><Project Path="old/A.csproj"/><Project Path="old/B.csproj"/></Solution>'
        $healthy = New-File (Join-Path $root 'Healthy.slnx') -Content '<Solution><Project Path="A.csproj"/></Solution>'
        Mock Get-TreeFile -ModuleName Fragment { $a; $b }
        @(Get-DotNetRelocationPlan $healthy $root).Count | Should -Be 0
        Should -Invoke Get-TreeFile -ModuleName Fragment -Times 0 -Exactly
        @(Get-DotNetRelocationPlan $solution $root).Count | Should -Be 1
        Should -Invoke Get-TreeFile -ModuleName Fragment -Times 1 -Exactly
    }

    It 'excludes build copies, rejects ambiguous source matches, and returns nothing for a missing file' {
        $root = (New-Item -ItemType Directory -Path "$TestDrive/search").FullName
        foreach ($name in 'A','B','artifacts') {
            $dir = New-Item -ItemType Directory -Path (Join-Path $root $name)
            [IO.File]::WriteAllText((Join-Path $dir 'Moved.csproj'),'<Project />')
        }
        { Find-RelocatedProject 'Moved.csproj' $root } | Should -Throw '*Ambiguous*'
        Remove-Item -LiteralPath "$root/B/Moved.csproj"
        Find-RelocatedProject 'Moved.csproj' @($root,"$root/A") | Should -Be (Join-Path $root 'A/Moved.csproj')
        Find-RelocatedProject 'Unknown.csproj' $root | Should -BeNullOrEmpty
    }

    It 'locates only literal references, preserving comments and MSBuild expressions' {
        $text = '<Project><ItemGroup><!-- <ProjectReference Include="A.csproj"/> --><ProjectReference Include="$(lib)/A.csproj"/><ProjectReference Include=''A&amp;B.csproj''/></ItemGroup></Project>'
        $entries = @(Get-DotNetPathEntry 'App.csproj' $text)
        $entries.Count | Should -Be 1
        $entries[0].Value | Should -Be 'A&B.csproj'
        $text.Substring($entries[0].Start,$entries[0].Length) | Should -Be 'A&amp;B.csproj'
    }
}
