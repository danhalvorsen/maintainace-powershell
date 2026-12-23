function Get-NpmDependencyKey {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [ValidateSet('Runtime', 'Development')][string]$Kind = 'Runtime',
        [string]$Name
    )

    if ($Kind -eq 'Development') { 'devDependencies' } else { 'dependencies' }
    if ($Name) { $Name }
}
