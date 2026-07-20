# variables.tf — terraform-google-network-security-gateway-security-policy
#
# Standalone module: single keystone `google_network_security_gateway_security_policy.this`. This
# is the Secure Web Proxy GatewaySecurityPolicy — a named parent container holding a collection of
# GatewaySecurityPolicyRules. GatewaySecurityPolicyRule is its own top-level Terraform resource
# with its own full argument set, modeled by the sibling module
# `terraform-google-network-security-gateway-security-policy-rule` — NOT a for_each nested block here.
# This module correctly stays standalone rather than becoming composite.
#
# NO `labels` VARIABLE — confirmed absent from both the Argument Reference and Attributes
# Reference (no `labels`, no `terraform_labels`, no `effective_labels` anywhere in the schema).
#
# NO `project` VARIABLE — house rule. This resource also has no `parent` argument to expose as a
# scoping exception (unlike the security-profile/-security-profile-group siblings).
#
# Verified against the live `hashicorp/google ~> 7.0` schema (v7.39.0, provider_doc_id 12683979).

variable "name" {
 description = <<-EOT
 Name of the GatewaySecurityPolicy resource
 (`google_network_security_gateway_security_policy.this.name`). Required. The confirmed live
 executable example passes only the short segment (e.g. `"my-gateway-security-policy"`), not
 the full `projects/{project}/locations/{location}/gatewaySecurityPolicies/{...}` path some doc
 prose implies.

 The live doc's own printed name-pattern text ("gatewaySecurityPolicy should match the
 pattern:(^a-z?$)") is a confirmed, garbled doc-generation artifact — that pattern would only
 match an empty string or a single lowercase letter, and is not a real, confirmable format
 constraint. This same garbled fragment recurs verbatim on the sibling rule module's own `name`
 field — a reproducible doc anomaly, not a one-off typo. This module deliberately does NOT
 encode a hardcoded name-format regex from this broken text; it validates only that `name` is a
 non-empty, trimmed string.

 Force-new: part of this resource's own `id`
 (`projects/{{project}}/locations/{{location}}/gatewaySecurityPolicies/{{name}}`).
 EOT
 type = string

 validation {
 condition = length(trimspace(var.name)) > 0
 error_message = "name: must be a non-empty string."
 }
}

variable "description" {
 description = <<-EOT
 Free-text description of the policy
 (`google_network_security_gateway_security_policy.this.description`). Optional; defaults to
 `null`. Confirmed server-side ceiling of 1024 characters — documented here but NOT locally
 enforced via a `validation{}` length check, mirroring
 `terraform-google-network-security-security-profile-group`'s identical precedent for its own 512-char
 ceiling: GCP's server-side character counting is not guaranteed to exactly match a naive
 Terraform `length()` count.
 EOT
 type = string
 default = null
}

variable "tls_inspection_policy" {
 description = <<-EOT
 Reference to a TlsInspectionPolicy resource defining how TLS inspection is performed for any
 rule that enables it (`google_network_security_gateway_security_policy.this.tls_inspection_policy`).
 Optional; defaults to `null`.

 CONFIRMED DOC PROSE-VS-EXAMPLE CONFLICT: the Argument Reference text implies the `.name` form
 ("Name of a TlsInspectionPolicy resource..."), but this resource's own executable "Tls
 Inspection Basic" example wires it as
 `tls_inspection_policy = google_network_security_tls_inspection_policy.default.id` — the `.id`
 form. This module follows the executable example over the prose, per this catalog's own
 established precedent of trusting executable examples over inconsistent doc prose. Accepts
 `terraform-google-network-security-tls-inspection-policy`'s `id` output.

 Requires the referenced TlsInspectionPolicy's own full prerequisite chain (a Private CA pool +
 certificate authority + an IAM grant of `roles/privateca.certificateManager` to the
 NetworkSecurity service agent) — see this module's GCP Prerequisites.
 EOT
 type = string
 default = null
}

variable "location" {
 description = <<-EOT
 Location of the GatewaySecurityPolicy resource
 (`google_network_security_gateway_security_policy.this.location`). Optional; defaults to
 `"global"` (confirmed provider default — no doc-text bug found here). Not validated against a
 hardcoded location allow-list, consistent with this catalog's standing decision.

 Force-new: part of this resource's own `id`. Must match the `location` of any sibling
 `terraform-google-network-security-gateway-security-policy-rule` instance nested underneath it.
 EOT
 type = string
 default = "global"
}

variable "deletion_policy" {
 description = <<-EOT
 Whether Terraform is prevented from destroying this policy
 (`google_network_security_gateway_security_policy.this.deletion_policy`). One of `"DELETE"`,
 `"ABANDON"`, or `"PREVENT"`.

 Defaults to `"PREVENT"` — an explicit house extension over the provider's own native
 `"DELETE"` default, mirroring `terraform-google-network-security-url-lists` /
 `terraform-google-network-security-security-profile-group` /
 `terraform-google-network-security-address-group` / `terraform-google-kms-keyring` /
 `terraform-google-certificate-authority`'s identical reasoning. This policy container has a REAL,
 same-batch consuming rule resource (`terraform-google-network-security-gateway-security-policy-rule`),
 so an accidental destroy has a concrete, not merely hypothetical, blast radius across every
 rule nested underneath it.
 EOT
 type = string
 default = "PREVENT"

 validation {
 condition = contains(["DELETE", "ABANDON", "PREVENT"], var.deletion_policy)
 error_message = "deletion_policy: must be one of \"DELETE\", \"ABANDON\", or \"PREVENT\"."
 }
}

variable "timeouts" {
 description = <<-EOT
 Optional create/update/delete timeouts for
 `google_network_security_gateway_security_policy.this`. Confirmed against the live schema: all
 three operations default to 30 minutes.
 EOT
 type = object({
 create = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = null
}
