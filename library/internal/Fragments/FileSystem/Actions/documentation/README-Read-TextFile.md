# Read-TextFile

## Description

Reads an existing literal file path into one record with `Path`, `Text` and
`Encoding`. Detects Unicode byte-order marks; without a mark, assumes UTF-8.
Use `-StrictUtf8` to reject malformed input when decoding unmarked UTF-8.
No writes. File access and decoding errors propagate.

## Samples

`$document = Read-TextFile -Path 'C:\src\App.slnx' -StrictUtf8`
