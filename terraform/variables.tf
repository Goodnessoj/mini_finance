# Name of the resource group that contains the deployment.
variable "resource_group_name" {
  description = "resource group name"
}

# Azure region where the infrastructure will be created.
variable "location" {
  description = "Azure region"    
}

# Admin user for SSH access to the VM.
variable "admin_username" {
  description = "Admin user for SSH access"

}

# VM name used by the deployment.
variable "vm_name" {
  description = "VM name used by the deployment"
}

# Path to the SSH public key used for VM authentication.
variable "ssh_public_key" {
  description = "Path to SSH public key"
}

# VM size for the Linux virtual machine.
variable "vm_size" {
  description = "VM size for the Linux virtual machine"
}