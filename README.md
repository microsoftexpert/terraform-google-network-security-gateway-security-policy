# ☁️ Google Cloud Secure Web Proxy **GatewaySecurityPolicy** Terraform Module

> A named parent container holding a collection of GatewaySecurityPolicyRules, targeting
> `hashicorp/google ~> 7.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC)
![Provider](https://img.shields.io/badge/google-~%3E7.0-4285F4)
![Module](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)
![Posture](https://img.shields.io/badge/posture-plan--only-174EA6)

---

## 🧩 Overview

- Creates exactly one `google_network_security_gateway_security_policy` resource — a container
 holding a collection of GatewaySecurityPolicyRules and associated metadata.
- **GatewaySecurityPolicyRule is its own top-level Terraform resource** with its own full argument
 set, modeled by the sibling module `terraform-google-network-security-gateway-security-policy-rule` —
 not a `for_each` child collection here. This module correctly stays standalone rather than
 becoming composite.
- ⚠️ **Confirmed doc conflict**: the Argument Reference implies `tls_inspection_policy` takes a
 `.name` form, but the live executable example wires it as `.id`. This module follows the
 example.
- Confirmed `self_link` presence — a contrast against `terraform-google-network-security-url-lists`'s
 own confirmed absence of `self_link`.
- No `labels` field exists on this resource at all.
- `deletion_policy` defaults to `"PREVENT"` — and this now has real teeth, since the sibling rule
 module is a genuine, same-batch consumer, not a hypothetical one.

> 💡 **Why it matters:** This is the container Secure Web Proxy rules attach to — get its name and
> region right once, and every rule nested underneath references it cleanly.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
flowchart LR
 TLSIP["terraform-google-network-security-tls-inspection-policy<br/>(same tier, optional upstream)"]:::keystone
 THIS["terraform-google-network-security-gateway-security-policy<br/>(this module)"]:::thismodule
 RULE["terraform-google-network-security-gateway-security-policy-rule"]:::keystone

 TLSIP -->|"id -> tls_inspection_policy (optional)"| THIS
 THIS -->|"name -> gateway_security_policy (CONFIRMED — sibling's Required argument)"| RULE

 classDef thismodule fill:#4285F4,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
 classDef keystone fill:#174EA6,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
```

Validated via the Mermaid Chart MCP (`valid: true`). This is a genuine upgrade over
`terraform-google-network-security-url-lists`' own README, which correctly and honestly documented
having no consuming module at all — this module, by contrast, has a real one, authored in this
same batch. Note: `terraform-google-network-security-url-lists` is NOT drawn on this diagram — url lists
are consumed by the rule resource's `session_matcher`, not by this policy container directly.

---

## 🧬 What this builds

```mermaid
flowchart TB
 subgraph Inputs
 NAME["var.name"]
 LOC["var.location"]
 TLSIP["var.tls_inspection_policy"]
 end

 KEYSTONE["google_network_security_gateway_security_policy.this"]:::keystone

 subgraph Outputs
 ID["id"]
 SL["self_link"]
 NM["name"]
 end

 NAME --> KEYSTONE
 LOC --> KEYSTONE
 TLSIP --> KEYSTONE

 KEYSTONE --> ID
 KEYSTONE --> SL
 KEYSTONE --> NM

 classDef keystone fill:#174EA6,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
```

Validated via the Mermaid Chart MCP (`valid: true`).

**Resource inventory:** `google_network_security_gateway_security_policy.this` (1 resource).

---

## ✅ Provider / Versions

| Component | Requirement |
|---|---|
| Terraform | `>= 1.12.0` |
| `hashicorp/google` | `~> 7.0` (resolved v7.39.0 during authoring) |
| Provider block | None — the caller configures `google` |

**Schema notes that bite:**
- **Confirmed `self_link` presence** — contrast against `terraform-google-network-security-url-lists`.
- **Confirmed 1024-char `description` ceiling** — documented, not locally enforced.
- **`tls_inspection_policy` prose-vs-example conflict** — this module follows the `.id`-wiring
 executable example over the `.name`-implying prose.
- **Garbled `name` doc-pattern text** (`"gatewaySecurityPolicy should match the
 pattern:(^a-z?$)"`) — a confirmed doc-generation artifact, not a real constraint; this module
 validates only non-emptiness.
- **30-minute timeout default.**
- **Confirmed "User Project Overrides" support** — informational.

---

## 🔑 Required IAM Roles

- `roles/networksecurity.admin` — this library's established `network_security_*` family
 precedent; no narrower predefined role could be independently confirmed.

---

## ☁️ GCP Prerequisites

- `networksecurity.googleapis.com` enabled.
- If setting `tls_inspection_policy`: the referenced TlsInspectionPolicy resource requires its own
 prerequisite chain — a Private CA pool + certificate authority + an IAM grant of
 `roles/privateca.certificateManager` to the NetworkSecurity service agent, confirmed directly
 from this resource's own live Example Usage block. Allow for IAM propagation delay.

---

## 📁 Module Structure

```
terraform-google-network-security-gateway-security-policy/
├── providers.tf
├── variables.tf # name, description, tls_inspection_policy, location, deletion_policy,...
├── main.tf # google_network_security_gateway_security_policy.this
├── outputs.tf # id, self_link, name — no labels
├── README.md
├── SCOPE.md
└── examples/
 └── basic/
```

---

## ⚙️ Quick Start

```hcl
module "gateway_security_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

  name = "casey-prod-gateway-security-policy"
}
```

---

## 🔌 Cross-Module Contract

**Consumes:**

| Input | Type | Source module |
|---|---|---|
| `tls_inspection_policy` | `string` (`.id` form) | `terraform-google-network-security-tls-inspection-policy` |

**Emits:**

| Output | Description | Consumed by |
|---|---|---|
| `id` | `projects/{{project}}/locations/{{location}}/gatewaySecurityPolicies/{{name}}` | Operational reference |
| `self_link` | Full GCP API URL — confirmed present | Operational reference |
| `name` | Echoes `var.name` | `terraform-google-network-security-gateway-security-policy-rule`'s `gateway_security_policy` argument — a real, confirmed, same-batch relationship |

No labels-related output — none exist on this resource.

---

## 📚 Example Library

<details><summary><strong>1 · Minimal policy — name only</strong></summary>

```hcl
module "gateway_security_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

  name = "casey-basic-gateway-security-policy"
}
```

</details>

<details><summary><strong>2 · With a description</strong></summary>

```hcl
module "gateway_security_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

  name        = "casey-documented-gateway-security-policy"
  description = "Secure Web Proxy policy for corporate egress"
}
```

</details>

<details><summary><strong>3 · Relying on the default deletion_policy = "PREVENT"</strong></summary>

```hcl
module "gateway_security_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

  name = "casey-protected-gateway-security-policy"
}
```

> ℹ️ No `deletion_policy` set here — the module default of `"PREVENT"` applies, and now has real
> teeth since the sibling rule module is a genuine consumer.

</details>

<details><summary><strong>4 · deletion_policy = "DELETE" opt-out</strong></summary>

```hcl
module "gateway_security_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

  name            = "casey-scratch-gateway-security-policy"
  deletion_policy = "DELETE"
}
```

> ⚠️ The house default is `"PREVENT"` — an accidental destroy has a concrete blast radius across
> every rule nested underneath this policy.

</details>

<details><summary><strong>5 · deletion_policy = "ABANDON"</strong></summary>

```hcl
module "gateway_security_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

  name            = "casey-migrating-gateway-security-policy"
  deletion_policy = "ABANDON"
}
```

</details>

<details><summary><strong>6 · Explicit non-"global" location</strong></summary>

```hcl
module "gateway_security_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

  name     = "casey-regional-gateway-security-policy"
  location = "us-central1"
}
```

</details>

<details><summary><strong>7 · tls_inspection_policy wired to a literal id</strong></summary>

```hcl
module "gateway_security_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

  name                  = "casey-tls-inspecting-gateway-security-policy"
  location              = "us-central1"
  tls_inspection_policy = "projects/casey-prod/locations/us-central1/tlsInspectionPolicies/casey-tls-policy"
}
```

> ℹ️ The live doc prose implies a `.name` form for this field, but the executable example wires
> `.id` — this module follows the example. `terraform-google-network-security-tls-inspection-policy` did
> not exist as `.tf` files in this repo when this module was first authored (a genuine forward
> reference); it now ships as part of this same tier.

</details>

<details><summary><strong>8 · Absence of a labels input, made explicit</strong></summary>

```hcl
module "gateway_security_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

  name = "casey-nolables-gateway-security-policy"
  # No `labels` argument exists — this resource's schema has no labels field at all.
}
```

> ⚠️ Unlike most modules in this catalog, there is no `labels` variable here — confirmed absent
> from both the Argument Reference and Attributes Reference.

</details>

<details><summary><strong>9 · Custom timeouts</strong></summary>

```hcl
module "gateway_security_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

  name = "casey-timeout-gateway-security-policy"

  timeouts = {
    create = "15m"
    delete = "15m"
  }
}
```

</details>

<details><summary><strong>10 · Multiple policies via root-module for_each</strong></summary>

```hcl
locals {
  gateway_policies = {
    egress  = "casey-egress-gateway-security-policy"
    ingress = "casey-ingress-gateway-security-policy"
  }
}

module "gateway_security_policy" {
  source   = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"
  for_each = local.gateway_policies

  name = each.value
}
```

</details>

<details><summary><strong>11 · Consuming id/self_link/name outputs diagnostically</strong></summary>

```hcl
module "gateway_security_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

  name = "casey-diagnostic-gateway-security-policy"
}

output "policy_id" {
  value = module.gateway_security_policy.id
}

output "policy_self_link" {
  value = module.gateway_security_policy.self_link
}

output "policy_name" {
  value = module.gateway_security_policy.name
}
```

</details>

<details><summary><strong>12 · 🏗️ End-to-end composition</strong></summary>

A REAL module-to-module composition — not a hypothetical placeholder, since the sibling rule
module is authored in this same batch.

```hcl
module "gateway_security_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

  name     = "casey-prod-gateway-security-policy"
  location = "us-central1"
}

module "gateway_security_policy_rule" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy-rule.git?ref=v1.0.0"

  name                    = "casey-prod-allow-corp-rule"
  gateway_security_policy = module.gateway_security_policy.name
  location                = "us-central1"
  priority                = 1000
  #... enabled, session_matcher, basic_profile, etc.
}
```

</details>

---

## 📥 Inputs

| Variable | Type | Default | Notes |
|---|---|---|---|
| `name` | `string` | — (required) | Force-new; validated non-empty only — no format regex |
| `description` | `string` | `null` | 1024-char server-side ceiling, not locally enforced |
| `tls_inspection_policy` | `string` | `null` | `.id` form per executable example, not `.name` per prose |
| `location` | `string` | `"global"` | Confirmed provider default |
| `deletion_policy` | `string` | `"PREVENT"` | Closed enum; house extension over provider default |
| `timeouts` | `object({...})` | `null` | create/update/delete, all default 30 minutes |

No `labels` variable — confirmed absent from this resource's schema entirely.

---

## 🧾 Outputs

| Output | Description |
|---|---|
| `id` | `projects/{{project}}/locations/{{location}}/gatewaySecurityPolicies/{{name}}` |
| `self_link` | Full GCP API URL — confirmed present |
| `name` | Echoes `var.name` |

No labels-related outputs — none exist.

---

## 🧠 Architecture Notes

- **Confirmed `self_link` presence** on this resource.
- **`tls_inspection_policy` prose-vs-example conflict**: prose says `.name`, the example wires
 `.id`. This module follows the example. Requires the referenced policy's own confirmed
 prerequisite chain (Private CA pool + IAM grant).
- **Garbled `name` doc-pattern text**: not a real constraint — validated as non-empty only.
- **No `labels` field**: a genuine schema gap.
- **Real, same-batch consumer relationship**: `terraform-google-network-security-gateway-security-policy-rule`
 consumes this module's `name` output, replacing what would otherwise have been another
 "no consumer" gap in this sub-family.

---

## 🧱 Design Principles

| Concern | Secure default | Opt-out (explicit) |
|---|---|---|
| Accidental destroy of a container with real, wired rule consumers | `deletion_policy = "PREVENT"` (house extension over the provider's native `"DELETE"` default) | Caller sets `"DELETE"` explicitly for genuinely disposable/scratch policies |

---

## 🚀 Runbook

```powershell
cd terraform-google-network-security-gateway-security-policy
terraform init -backend=false
terraform validate
terraform fmt -check
```

Import supports three formats (full id, `{{project}}/{{location}}/{{name}}`,
`{{location}}/{{name}}`) — informational.

---

## 🧪 Testing

`validate`/`fmt` confirm internal type/reference consistency but cannot confirm a referenced
`tls_inspection_policy` id actually resolves, nor confirm the real Secure Web Proxy semantics of
any downstream rule — only a real `plan`/`apply` against a live project would.

---

## 💬 Example Output

```
$ terraform output
id = "projects/casey-prod/locations/global/gatewaySecurityPolicies/casey-prod-gateway-security-policy"
self_link = "https://networksecurity.googleapis.com/v1/projects/casey-prod/locations/global/gatewaySecurityPolicies/casey-prod-gateway-security-policy"
name = "casey-prod-gateway-security-policy"
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| A sibling rule module instance fails to apply with a not-found error against this policy | A mismatched `location` between this policy and the rule module instance — the rule's own `id` path nests under this policy's `location` segment | Ensure the rule module's `location` matches this module's `location` exactly |
| Apply fails referencing `tls_inspection_policy` | The referenced TlsInspectionPolicy resource's own prerequisite chain (CA pool + IAM grant) was not satisfied | Confirm the referenced policy exists and its prerequisite IAM grant has propagated |
| Destroy fails / requires two-step apply | `deletion_policy = "PREVENT"` (the default) | Set `deletion_policy = "DELETE"` explicitly, `apply`, then destroy |

---

## 🔗 Related Docs

- [`google_network_security_gateway_security_policy` provider docs](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_security_gateway_security_policy)
- `terraform-google-network-security-gateway-security-policy-rule` — confirmed real downstream consumer
- `terraform-google-network-security-tls-inspection-policy` — optional upstream producer
- This module's `SCOPE.md`
