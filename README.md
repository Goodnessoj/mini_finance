# Mini Finance Deployment Guide

This repository deploys a simple Azure-based web application using Terraform for infrastructure and Ansible for configuration and application deployment.

The flow is:

1. Generate an SSH key pair.
2. Configure Terraform variables.
3. Create Azure infrastructure with Terraform.
4. Capture the public IP address of the VM.
5. Point Ansible at the new VM.
6. Run the Ansible playbook to install Nginx and deploy the site.

## Repository Structure

```text
mini-finance/
├── README.md
├── .gitignore
├── ansible/
│   ├── inventory.ini
│   └── site.yml
└── terraform/
	├── main.tf
	├── output.tf
	├── providers.tf
	├── terraform.tfvars
	├── terraform.tfvars.example
	└── variables.tf
```

### What each file does

- terraform/main.tf creates the Azure resource group, virtual network, subnet, network security group, public IP, network interface, and Linux virtual machine.
- terraform/providers.tf configures the Azure provider and required Terraform version.
- terraform/variables.tf declares the input variables used by the Terraform configuration.
- terraform/terraform.tfvars stores the actual deployment values and is ignored by Git.
- terraform/terraform.tfvars.example shows the expected values and can be copied to terraform.tfvars.
- terraform/output.tf exposes the VM public IP after deployment.
- ansible/inventory.ini defines the target host for Ansible.
- ansible/site.yml installs Nginx and Git, clones the application, copies the site files to the web root, and verifies the deployment.

## Prerequisites

Make sure you have these tools installed locally:

- Terraform 3.0 or newer
- Ansible
- Azure CLI
- OpenSSH client tools

You also need an Azure subscription and permission to create resources.

## Step 1: Generate an SSH Key Pair

Generate the SSH key pair that Terraform will use to authenticate to the VM.

```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa_mini_finance
```

This creates:

- Private key: `~/.ssh/id_rsa_mini_finance`
- Public key: `~/.ssh/id_rsa_mini_finance.pub`

The private key stays on your machine. The public key is referenced by Terraform.

## Step 2: Review Terraform Variables

The deployment values live in `terraform/terraform.tfvars`.

If you need to recreate it from the example file, copy:

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

Adjust the values if needed, especially the SSH key path and any Azure naming preferences.

## Step 3: Initialize Terraform

From the `terraform` directory, initialize the providers and backend plugins.

```bash
cd terraform
terraform init
```

## Step 4: Review the Plan

Validate the infrastructure plan before creating anything.

```bash
terraform plan
```

## Step 5: Apply the Terraform Configuration

Create the Azure resources and the VM.

```bash
terraform apply
```

Confirm the apply when prompted.

When the deployment finishes, Terraform prints the VM public IP from output.tf.

You can also read it directly with:

```bash
terraform output public_ip
```

## Step 6: Update the Ansible Inventory

Edit ansible/inventory.ini and replace the host IP with the public IP produced by Terraform.

The inventory should look like this:

```ini
[web]
<terraform-public-ip>

[web:vars]
ansible_user=azureuser
ansible_ssh_private_key_file=~/.ssh/id_rsa_mini_finance
ansible_python_interpreter=/usr/bin/python3
```

If you change the admin username or key path in Terraform, make sure the inventory matches.

## Step 7: Run the Ansible Playbook

From the repository root, run the playbook against the inventory.

```bash
ansible-playbook -i ansible/inventory.ini ansible/site.yml
```

The playbook performs three main actions:

1. Installs Nginx and Git on the VM.
2. Clones the application source code and copies it into `/var/www/html`.
3. Verifies that the site responds over HTTP.

## Deployment Notes

- The terraform.tfvars file is ignored by Git, so you can keep local secrets and machine-specific values there.
- The Ansible playbook verifies the site using the host from the `web` inventory group, so it follows the current Terraform output.
- The VM uses SSH key authentication, so the private key path in Ansible must match the key generated in Step 1.

## Cleanup

To remove the infrastructure when you are done:

```bash
cd terraform
terraform destroy
```

Confirm the destroy prompt to delete the Azure resources.
