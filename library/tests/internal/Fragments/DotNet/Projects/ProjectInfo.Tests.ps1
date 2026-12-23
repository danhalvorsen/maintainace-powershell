#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../../internal/Fragment.psm1')
}

Describe 'Project filename discovery' {
    It 'classifies a stream of missing paths while keeping generic projects opt-in' {
        $paths = 'missing/A.FSPROJ','missing/B.proj','missing/C.csproj.user','missing/D.vbproj/'
        @($paths | Test-DotNetProjectFileName) | Should -Be @($true,$false,$false,$false)
        @($paths | Where-Object { Test-DotNetProjectFileName $_ -IncludeGeneric }) | Should -Be @($paths[0],$paths[1])
    }
}

Describe 'Evaluated package reference pipeline' {
    It 'filters projected records without leaking central versions between evaluations' {
        $first = @{ Properties = @{ ManagePackageVersionsCentrally = 'true' }; Items = @{
            PackageVersion = @(@{ Identity = 'Keep'; Version = '1.2' })
            PackageReference = @(@{ Identity = 'Skip' }, @{ Identity = 'Keep' })
        } }
        $second = @{ Properties = @{}; Items = @{ PackageReference = @(@{ Identity = 'Keep' }) } }
        $kept = @($first, $second | Get-EvaluatedPackageReference | Where-Object Name -eq Keep)
        $kept.Count | Should -Be 2
        $kept[0].RequestedVersion | Should -Be '1.2'
        $kept[1].RequestedVersion | Should -BeNullOrEmpty
        @(@() | Get-EvaluatedPackageReference).Count | Should -Be 0
    }
}

Describe 'Evaluated .NET project information' -Tag 'DotNetIntegration' {
    It 'keeps framework-specific kinds and dependencies separate without restoring packages' {
        $library = New-File (Join-Path $TestDrive 'Lib.proj') -Content '<Project/>'
        $project = New-File (Join-Path $TestDrive 'Multi.proj') -Content @'
<Project>
  <PropertyGroup>
    <TargetFrameworks>net9.0;net10.0</TargetFrameworks><OutputType>Exe</OutputType>
    <ManagePackageVersionsCentrally>true</ManagePackageVersionsCentrally>
    <IsTestProject Condition="'$(TargetFramework)' == 'net10.0'">true</IsTestProject>
  </PropertyGroup>
  <ItemGroup Condition="'$(TargetFramework)' == 'net10.0'">
    <ProjectReference Include="Lib.proj"/>
    <PackageVersion Include="Example" Version="1.2.3"/>
    <PackageReference Include="Example"/>
  </ItemGroup>
</Project>
'@
        $records = @($project | Get-DotNetProjectInfo)
        $records.Count | Should -Be 2
        $console = $records | Where-Object Kind -eq Console
        $console.ProjectReferences.Count | Should -Be 0
        $console.PackageReferences.Count | Should -Be 0
        $test = $records | Where-Object Kind -eq Test
        $test.Framework | Should -Be 'net10.0'
        $test.ProjectReferences | Should -Be @($library)
        $test.PackageReferences[0].Name | Should -Be 'Example'
        $test.PackageReferences[0].RequestedVersion | Should -Be '1.2.3'
        @(Get-DotNetProjectInfo $project -Kind Library).Count | Should -Be 0
    }
}
