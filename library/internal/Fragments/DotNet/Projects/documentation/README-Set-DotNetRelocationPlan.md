# Set-DotNetRelocationPlan

## Description

Applies a complete trusted relocation plan under one approval. Rejects changed original text, replaces each file individually, and emits its path. Requires exclusive write access. An I/O failure can leave earlier files updated.

## Samples

Preflight checks the exact text, encoding and byte-order mark of every original before the filesystem writer stages any replacements.

`if ($plan.Count) { Set-DotNetRelocationPlan -Plan $plan -WhatIf }`
