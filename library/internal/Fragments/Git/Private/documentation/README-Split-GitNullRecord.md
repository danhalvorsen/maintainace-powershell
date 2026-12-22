# Split-GitNullRecord

## Description

Private parser for raw `git -z` output. Emits nonempty records in order, preserving whitespace and embedded newlines. Does not interpret status codes or rename pairs.

## Samples

Inside the fragment module: `Split-GitNullRecord -Text $raw`
