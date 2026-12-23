function Get-EvaluatedPackageReference {
    [CmdletBinding()]
    param([Parameter(Mandatory, ValueFromPipeline)]$Evaluation)

    process {
        $central = @{}
        if ($Evaluation.Properties.ManagePackageVersionsCentrally -eq 'true') {
            foreach ($entry in $Evaluation.Items.PackageVersion) { $central[$entry.Identity] = $entry.Version }
        }
        foreach ($entry in $Evaluation.Items.PackageReference) {
            $version = if ($entry.VersionOverride) { $entry.VersionOverride }
                elseif ($entry.Version) { $entry.Version }
                else { $central[$entry.Identity] }
            [pscustomobject]@{ Name = $entry.Identity; RequestedVersion = $version }
        }
    }
}
