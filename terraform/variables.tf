variable "subscription_id" {
  description = "44d80e79-9051-4a78-b819-ed7e1db15997"
  type        = string
}

variable "resource_group_name" {
  description = "RG-Birlasoft03"
  type        = string
}

variable "location" {
  description = "centralindia"
  type        = string
}

variable "vm_size" {
  description = "Standard_B1s"
  type        = string
}

variable "admin_username" {
  description = "Ubuntu VM administrator username"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC5TowK8I1q+hw8ZkYBFJpN4iptuVFhfvBYO7xI49DBpx/0VoZ5m8y/u8U+YdrsnW/tBIlRaHxAgKXl0qcrE5kjSkAXU7IhTXfC7ehJgOLKPMTu5+yYB07mpqdQm6uESrFsST964ZBeT/EQ/K05D/B5eQ0ubI4EfJe3gaK6+6Hm1TtDd9Sf0dsECdbwdE2DRlkVLOCMwPAOflYNC0Z3Xuw12SH+mRdrq1QRkjoQpoSg7GlDRFYiJCNq6szvCkYXKL8/gjkD+uuLGfqFSrutTq527eYvq4ZCSy1RhAgsUcTeqvOVErh1VVOPb1Hf2Ln/CiLGaBOHNsOd7lgLTbB2P2+ZyluxDdChHNS3lQLkdf0eKhoMWYaoGsWCSacRcLgeHmyhQSiCkDEfRYGXeB4JHeQo38Zj4tOek/eMdGYmKrY6pU16+7bidOzCjbSeldfVFrNcb1CeK/GN2vSks/GkZyzKeUlVC5nLyvwTUPqsV0b89F/hVJSeeew/iuyXQzdTBJ5d/0pXqkpOsNhJIZ+UrIi75FJ1ujgdPgTJ3GIsdTayB+Z9iiR6AHXJGZZZfukyL9S4aumyOIIY+5MLGRD/r/Bs/EqMZBoSTHyeRpzt8BuRTjcaTWSWzHrevxw966B53dGOZIwncZFgw4/JF0p4wnsPiBa5ywkC6y1Sjl/5ozYp2Q== root@WD103178166170platinumcloudRGOb5aneD7"
  type        = string
}

variable "allowed_ssh_ip" {
  description = "Approved public IP address for SSH access in CIDR format"
  type        = string
}

variable "runtime_identity_id" {
  description = "Trainer-provided managed identity resource ID"
  type        = string
}

variable "tags" {
  description = "Azure resource tags"
  type        = map(string)
  default = {
    Project = "LightWatch"
  }
}