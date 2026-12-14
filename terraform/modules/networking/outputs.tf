output "subnet_ids" {
  description = "Subnet id''s created for the environment"
  value       = { for k, s in azurerm_subnet.this : k => s.id }
}
output "nsg_id" {
  description = "Nsg id created for the environment"
  value       = azurerm_network_security_group.this.id
}
