# Read-PowerShellDataFile

## Description

Reads a literal PSD1 path with PowerShell's restricted data-file importer.
Returns the imported hashtable. Missing, unreadable or invalid data files
raise an error; no writes or script execution are requested.

## Samples

`$catalog = Read-PowerShellDataFile -Path 'C:\src\Endpoints.psd1'`
