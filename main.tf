# main.tf — terraform-google-network-security-gateway-security-policy
#
# Standalone module: single keystone resource, no child collection — GatewaySecurityPolicyRule is
# its own top-level resource, modeled by the sibling
# terraform-google-network-security-gateway-security-policy-rule module. Does NOT emit `project`. Does
# NOT emit a `labels` argument — confirmed absent from this resource's schema entirely.

resource "google_network_security_gateway_security_policy" "this" {
 name = var.name
 location = var.location

 description = try(var.description, null)
 tls_inspection_policy = try(var.tls_inspection_policy, null)
 deletion_policy = var.deletion_policy

 dynamic "timeouts" {
 for_each = var.timeouts != null ? [var.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}
