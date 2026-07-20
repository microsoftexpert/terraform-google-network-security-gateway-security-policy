# This resource has NO labels/terraform_labels/effective_labels attributes at all (confirmed
# directly against the live schema this session) — no labels-related output exists here.

output "id" {
 description = "Terraform-internal id, format `projects/{{project}}/locations/{{location}}/gatewaySecurityPolicies/{{name}}`."
 value = google_network_security_gateway_security_policy.this.id
}

output "self_link" {
 description = "Server-defined full URL of this GatewaySecurityPolicy resource. CONFIRMED PRESENT — a contrast against terraform-google-network-security-url-lists' own confirmed absence of self_link."
 value = google_network_security_gateway_security_policy.this.self_link
}

output "name" {
 description = "The policy's name (echoes `var.name`). CONFIRMED REAL CONSUMER: terraform-google-network-security-gateway-security-policy-rule's own Required `gateway_security_policy` argument consumes this exact output, per that module's own executable Example Usage."
 value = google_network_security_gateway_security_policy.this.name
}
