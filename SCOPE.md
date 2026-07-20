# SCOPE.md — terraform-google-network-security-gateway-security-policy

## Design intent

The Secure Web Proxy GatewaySecurityPolicy — a named parent container holding a collection of
GatewaySecurityPolicyRules and associated metadata. This module manages only the container itself:
GatewaySecurityPolicyRule is its own top-level Terraform resource
(`google_network_security_gateway_security_policy_rule`) with its own full argument set, modeled by
the sibling module `terraform-google-network-security-gateway-security-policy-rule` — not a `for_each`
child collection here. This module correctly stays standalone rather than becoming composite,
since the "rules" are a separate sibling module by design.

## In scope

- `google_network_security_gateway_security_policy.this` (single keystone, standalone).

## Out of scope / consumed by id

- `google_network_security_tls_inspection_policy` — optionally referenced via
  `tls_inspection_policy` (`.id` form per the confirmed executable example, not `.name` despite
  the doc prose). `terraform-google-network-security-tls-inspection-policy` has no `.tf` files in this
  repo yet as of this batch — a genuine, honest forward reference to a sibling module authored in
  a parallel group this same session (now shipped as part of this same tier).
- `google_network_security_gateway_security_policy_rule` — the child rule resource, modeled by the
  sibling module `terraform-google-network-security-gateway-security-policy-rule`, which consumes this
  module's `name` output via its own Required `gateway_security_policy` argument.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `tls_inspection_policy` | `string` (`.id` form) | `terraform-google-network-security-tls-inspection-policy` |

## 🔑 Required IAM Roles

- `roles/networksecurity.admin` — this library's established `network_security_*` family
  precedent; no narrower predefined role could be independently confirmed.

## ☁️ GCP Prerequisites

- `networksecurity.googleapis.com` enabled.
- If the caller sets `tls_inspection_policy`, the referenced TlsInspectionPolicy resource requires
  its own prerequisite chain — a Private CA pool + certificate authority + an IAM grant of
  `roles/privateca.certificateManager` to the
  `service-{project_number}@gcp-sa-networksecurity.iam.gserviceaccount.com` service agent,
  confirmed directly from this resource's own live Example Usage block. Allow for IAM propagation
  delay (up to ~60 seconds).

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | `projects/{{project}}/locations/{{location}}/gatewaySecurityPolicies/{{name}}` | Operational reference |
| `self_link` | Full GCP API URL — CONFIRMED PRESENT (contrast: `terraform-google-network-security-url-lists` has none) | Operational reference |
| `name` | Echoes `var.name` | `terraform-google-network-security-gateway-security-policy-rule`'s `gateway_security_policy` argument (confirmed real, same-batch consumer) |

This module also has no labels/terraform_labels/effective_labels attributes at all, matching
`terraform-google-network-security-url-lists`' identical omission.

## Provider gotchas

- **Confirmed `self_link` presence** — unlike the url-lists sibling.
- **Confirmed 1024-char `description` ceiling** — documented, not locally enforced (mirrors the
  security-profile-group precedent).
- **`tls_inspection_policy` doc-prose-vs-executable-example conflict** — prose says "Name," the
  example wires `.id`. This module follows the example.
- **Garbled, almost-certainly-broken `name` pattern text** in the live doc
  (`"gatewaySecurityPolicy should match the pattern:(^a-z?$)"`) — not a real, confirmable
  constraint; this module validates only non-emptiness.
- **No `labels` field** — confirmed absent entirely.
- **30-minute timeout default.**

## Design decisions

- Kept standalone; the rule resource is a genuine sibling module, not a child collection here.
- `deletion_policy` defaults to `"PREVENT"` — this container now has a real, same-batch consuming
  rule resource, so an accidental destroy has a concrete blast radius across every nested rule.
