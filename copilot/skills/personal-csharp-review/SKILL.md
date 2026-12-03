---
name: personal-csharp-review
description: Review C#, ASP.NET Framework or Core, NHibernate and NServiceBus changes using actual project/package versions and transaction ownership. Prefer this corrected personal procedure over legacy generic review checklists. Not an upgrade or test-suite audit.
---

# Review backend behavior

## Establish compatibility first

Read the owning project/framework/language settings, package metadata and relevant repository pattern. Distinguish classic .NET Framework ASP.NET MVC/Web API from ASP.NET Core and Windows Forms. Do not recommend unsupported APIs, async overloads or nullable syntax based on the machine's newest SDK.

Review the requested diff/files and necessary callers; do not run a full solution audit for a small change. Remain read-only unless fixes are requested separately.

## Behavioral checks

- Trace caller-visible input/output, validation, authorization, actor/target/tenant boundaries and existing serialized/HTTP/message contracts.
- Analyze null handling, resource ownership, cancellation and exception propagation. Report swallowed failures or misleading success paths; do not demand duplicate logging at every catch/rethrow boundary.
- Check sync-over-async against synchronization context, actual I/O and caller expectations. ConfigureAwait(false) is context-dependent, not a universal defect test.
- Respect established DI and lifetime ownership. Do not dispose shared/injected resources merely because they implement IDisposable.
- Prioritize demonstrated incorrect behavior over naming, magic-value or SOLID checklist violations. Add abstractions only for a concrete task need.

## ASP.NET compatibility

Classic Web API does not acquire Core behavior through [ApiController]. Inspect ModelState validation, filters, controller return types and global exception handling actually in use. Do not prescribe ActionResult<T>, ProblemDetails or ProducesResponseType without establishing supported dependencies and an approved contract change.

For Core, verify the actual configuration rather than assuming an attribute or middleware exists. Preserve API consumers' response shape/status/serialization expectations. Authentication attributes alone do not prove object-level or tenant authorization.

## NHibernate

Locate session/unit-of-work and transaction ownership, including filters, ambient transactions and message pipelines, before reporting a missing local BeginTransaction/Commit. Nested transaction advice can break existing atomicity.

Trace query execution and lazy access against session lifetime. Establish N+1 behavior, expected cardinality and paging before proposing eager fetches; FetchMany can duplicate rows or multiply joins. Check parameterization, flush behavior, concurrency and intentional cascades. Use APIs supported by the installed version, not a preferred query style as a correctness requirement.

## NServiceBus

Read the installed version, endpoint configuration, transport/persistence and handler/saga pattern. Check retries, duplicate delivery, idempotency, external side effects, outbox boundaries, correlation, completion and contract compatibility.

A saga may legitimately persist business state. Not every handled message starts the saga. Do not prescribe a universal timeout-cancellation API: verify version-specific behavior and guard stale/obsolete timeout work when appropriate. Keep Send/Publish semantics tied to the actual message contract and routing.

## Output and verification

Lead with evidence-backed findings ordered by impact: file/line or symbol, triggering condition, concrete consequence and focused remediation/test. Separate optional design/style suggestions. Report scope and actual checks, including unavailable runtime/dependency evidence; do not claim builds/tests ran. Prefer targeted integration/contract evidence for transaction, serialization and messaging changes.

For an explicit exploit/vulnerability audit, use the host's required security workflow instead of presenting this correctness review as a completed security assessment.
