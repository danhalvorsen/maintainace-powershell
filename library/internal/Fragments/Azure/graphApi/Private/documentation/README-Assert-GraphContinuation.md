# Assert-GraphContinuation

## Description

Checks that a continuation is an absolute URL for the original catalog endpoint
with a nonempty query. Returns the opaque link unchanged or throws without
logging its token. Used for paging and delta checkpoints.

## Samples

Inside the fragment module, validate a provider-issued continuation before use:

```powershell
Assert-GraphContinuation -Link $nextLink -Endpoint $request.Uri
```
