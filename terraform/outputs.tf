output "resource_group_name" {
  description = "Azure Resource Group name"
  value       = data.azurerm_resource_group.lightwatch.name
}

output "vm_name" {
  description = "LightWatch VM name"
  value       = azurerm_linux_virtual_machine.lightwatch.name
}

output "vm_public_ip" {
  description = "Public IP address of LightWatch VM"
  value       = azurerm_public_ip.lightwatch.ip_address
}

output "vm_private_ip" {
  description = "Private IP address of LightWatch VM"
  value       = azurerm_network_interface.lightwatch.private_ip_address
}

output "vm_id" {
  description = "Azure VM resource ID"
  value       = azurerm_linux_virtual_machine.lightwatch.id
}

output "vnet_name" {
  description = "Virtual Network name"
  value       = azurerm_virtual_network.lightwatch.name
}