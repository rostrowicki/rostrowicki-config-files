---
name: personal-angular-review
description: Review Angular, AngularJS, TypeScript, templates, forms, routing and RxJS for evidence-backed behavioral defects. Prefer this corrected personal procedure over legacy generic review checklists. Not a migration or test-suite audit.
---

# Review frontend behavior

## Scope and evidence

1. Establish the requested files/change; read adjacent callers only to resolve a concrete concern. Reviews are read-only unless fixes are separately requested.
2. Read the owning manifest, Angular workspace/compiler configuration and relevant established pattern. Detect Angular versus AngularJS, actual package versions, standalone versus NgModule structure and available syntax.
3. Follow the real data/event flow and identify caller-visible effects. Separate a bug from an optional convention or modernization.
4. Do not prescribe a different state library, reactive forms, FormBuilder, OnPush, new control flow or lazy modules merely because they are newer/preferred. Preserve compatible legacy boundaries.

## Correctness checks

- Check nullability, narrowed types, input mutation, output contracts, route reuse, stale async results and DI lifetimes. Avoid speculative casts and unrelated type/style churn.
- Trace RxJS operator semantics: cancellation versus ordering versus concurrency. Determine whether writes can be cancelled or duplicated; check the resulting user-visible state.
- Evaluate actual observable lifetime. HttpClient responses normally complete; a finite subscription is not automatically a leak. Long-lived streams, nested subscriptions and retained effects need appropriate teardown and error handling.
- Check loading/error/reset behavior, retry safety and explicit failure reporting. A catchError that returns an empty success-shaped value can hide failure; do not require error handling in a particular layer without examining the contract.
- For forms, inspect disabled fields, value versus getRawValue, nullable/nonNullable controls, pending async validation, cross-field validation and reset semantics. Do not assume every reset sets every control to null.
- For templates/lists, check identity, stale bindings, measurable repeated work and accessibility. Template method calls or missing trackBy are not automatically correctness defects.
- Route guards support UX but do not replace backend authorization. Trace actor/target/tenant boundaries where affected.

## Rendering and data safety

Angular sanitizes ordinary HTML-context [innerHTML] bindings and escapes interpolation. Do not claim [innerHTML] universally bypasses sanitization or recommend bypassSecurityTrustHtml as a generic fix. Inspect bypassSecurityTrust* provenance, direct DOM sinks, dynamic executable templates and context-specific URL/resource handling. AngularJS has different trust/lifecycle APIs; verify those separately.

Do not infer that transient component state containing business data is itself a vulnerability. Establish exposure, lifetime and a concrete unintended reader. Never reproduce secrets or customer data in findings.

## Output and verification

Lead with actionable findings ordered by impact. Each needs file/line or symbol, triggering condition, concrete consequence and focused fix/verification. State inspected scope and actual checks; do not claim tests ran. Put optional modernization separately and omit low-value style commentary. If no defects are established, say so and identify meaningful verification limits.

For an explicit exploit/vulnerability audit, use the host's required security workflow rather than relabeling this correctness review as a completed security assessment.

References, when needed: https://angular.dev/best-practices/security and https://angular.dev/reference/versions . Match documentation to the project's actual version.
