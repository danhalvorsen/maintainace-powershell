# Set-DotNetRelocationPlan

## Description

Applies a complete trusted relocation plan under one approval. Rejects changed original text, replaces each file individually, and emits its path. Requires exclusive write access. An I/O failure can leave earlier files updated.

## Samples

`if ($plan.Count) { Set-DotNetRelocationPlan -Plan $plan -WhatIf }`
