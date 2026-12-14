output "resource_group_name" {
  description = "Name of the resource group created for the environment"
  value       = azurerm_resource_group.env.name
}
output "stack_type" {
  description = "Type of stack deployed (paas or iaas)"
  value       = var.stack_type
}
output "endpoint_url" {
  description = "The url endpoint of the delivered app"
  value = var.stack_type == "paas" ? (
    "https://${module.app_stack[0].default_hostname}"
    ) : (
    "http://${module.compute_vm[0].public_ip_address}"
  )
}

output "vm_public_ip" {
  description = "IP address of the VM if stack type is iaas"
  value       = var.stack_type == "iaas" ? module.compute_vm[0].public_ip_address : "N/A"
}
output "vm_ssh_private_key" {
  description = "Cheia privata SSH generata dinamic pentru conectarea Ansible"
  value       = var.stack_type == "iaas" ? module.compute_vm[0].ssh_private_key : "N/A"
  sensitive   = true
}
