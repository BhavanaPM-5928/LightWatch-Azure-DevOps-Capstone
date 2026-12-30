# Use the resource group assigned by your trainer
data "azurerm_resource_group" "lightwatch" {
  name = var.resource_group_name
}

# Virtual Network
resource "azurerm_virtual_network" "lightwatch" {
  name                = "lightwatch-vnet"
  address_space       = ["10.10.0.0/16"]
  location            = var.location
  resource_group_name = data.azurerm_resource_group.lightwatch.name
  tags                = var.tags
}

# Subnet
resource "azurerm_subnet" "lightwatch" {
  name                 = "lightwatch-subnet"
  resource_group_name  = data.azurerm_resource_group.lightwatch.name
  virtual_network_name = azurerm_virtual_network.lightwatch.name
  address_prefixes     = ["10.10.1.0/24"]
}

# Network Security Group
resource "azurerm_network_security_group" "lightwatch" {
  name                = "lightwatch-nsg"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.lightwatch.name
  tags                = var.tags

  security_rule {
    name                       = "AllowApprovedSSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.allowed_ssh_ip
    destination_address_prefix = "*"
  }
}
# Public IP
resource "azurerm_public_ip" "lightwatch" {
  name                = "lightwatch-public-ip"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.lightwatch.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}
# Network Interface
resource "azurerm_network_interface" "lightwatch" {
  name                = "lightwatch-nic"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.lightwatch.name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.lightwatch.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.lightwatch.id
  }
}
# Associate NSG with NIC
resource "azurerm_network_interface_security_group_association" "lightwatch" {
  network_interface_id      = azurerm_network_interface.lightwatch.id
  network_security_group_id = azurerm_network_security_group.lightwatch.id
}
# Ubuntu Linux Virtual Machine
resource "azurerm_linux_virtual_machine" "lightwatch" {
  name                = "lightwatch-vm"
  resource_group_name = data.azurerm_resource_group.lightwatch.name
  location            = var.location
  size                = var.vm_size
  admin_username      = var.admin_username

  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.lightwatch.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = trimspace(file("/root/.ssh/azure-vm.pub"))
  }
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  identity {
    type = "UserAssigned"

    identity_ids = [
      var.runtime_identity_id
    ]
  }

  tags = var.tags
}
