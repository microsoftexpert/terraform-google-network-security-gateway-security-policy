# Basic example — matches the README Quick Start.
#
# The caller's root module is responsible for configuring the `google` provider (ADC, WIF, or a
# service-account key per our authentication model); this example intentionally omits a
# `provider "google" {}` block for the same reason the module itself omits one.

terraform {
 required_version = ">= 1.12.0"

 required_providers {
 google = {
 source = "hashicorp/google"
 version = "~> 7.0"
 }
 }
}

module "gateway_security_policy" {
 source = "git::https://github.com/microsoftexpert/terraform-google-network-security-gateway-security-policy.git?ref=v1.0.0"

 name = "casey-prod-gateway-security-policy"
}

output "gateway_security_policy_id" {
 value = module.gateway_security_policy.id
}
