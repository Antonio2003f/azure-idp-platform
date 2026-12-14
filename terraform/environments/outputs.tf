output "resource_group_name" {
  description = "Name of the resource group created for the environment"
  value       = azurerm_resource_group.env.name
}
output "stack_type" {
  description = "Type of stack deployed (paas or iaas)"
  value       = var.stack_type
}
output "endpoint_url" {
  description = "URL-ul sau IP-ul public al aplicatiei livrate"
  value = var.stack_type == "paas" ? (
    "https://${module.app_stack[0].default_hostname}"
    ) : (
    "http://${module.compute_vm[0].public_ip}"
  )
}
output "vm_public_ip" {
  description = "IP-ul public al VM-ului (doar pentru IaaS)"
  value       = var.stack_type == "iaas" ? module.compute_vm[0].public_ip : "N/A"
}
output "vm_ssh_private_key" {
  description = "Cheia privata SSH generata dinamic pentru conectarea Ansible"
  value       = var.stack_type == "iaas" ? module.compute_vm[0].ssh_private_key : "N/A"
  sensitive   = true
}
