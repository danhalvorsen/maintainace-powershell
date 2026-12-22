#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../../internal/Fragment.psm1')
}

Describe 'Project relocation fragments' {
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
