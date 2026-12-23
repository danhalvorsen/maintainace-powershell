---
name: compose-workflow
description: Assemble existing PowerShell fragments into a narrowly scoped workflow or generate a composition script without duplicating implementation.
---

# Compose a workflow

1. State the desired outcome, target and explicit inputs. Separate discovery,
   change planning and mutations when the task changes system state.
2. Inspect the existing fragments and their actual parameters/output contracts.
   Confirm the pipeline types and cardinality. Reuse existing operations or
   introduce the smallest missing compatible leaf/adapter. Delegate discovery,
   validation and CLI calls to their existing owners instead of copying them.
   Check for reuse inside the participating fragments as well as in the entry
   point. Do not introduce a dependency between leaves with different contracts.
3. Write a small composition using explicit parameters and ordered fragment
   calls. Prefer pipeline composition where contracts match. Invoke existing
   module functions or script paths; avoid copying their bodies. Resolve the
   library relative to the script root or an explicitly supplied library root.
   For queries, apply [Pipes and Filters](../../policies/fragment-contracts.md#pipes-and-filters):
   show that fetched records can be filtered without querying the source again.
   When several lookups share an inventory, keep it scoped to this invocation.
   Pass it to the lookups explicitly; do not make a selector scan on demand.
4. Use `Composer.ps1` for runtime orchestration and `-Logging` where needed.
   Forward diagnostics deliberately and preserve error semantics. Ensure dry
   runs do not execute dependent steps requiring resources not yet created.
5. Verify the leaf and end-to-end behavior with isolated fixtures. Test no-op,
   failure propagation and clean output. Provide a usage example and document
   side effects and permissions. Return structured data; format only at a
   presentation boundary.

## When a generated script is requested

A builder constructs a structured composition definition; a renderer generates
source from that definition. Keep the builder, text renderer, syntax validator,
file write and execution independent. Reuse explicit fragment references rather
than concatenate executable implementation bodies. Validate parameter names and
pipeline contracts, quote literal arguments safely, reject unknown statements,
and parse generated source before saving. Do not evaluate arbitrary template
text. Run behavior tests on the generated result; do not execute it merely
because the request was to generate it.
