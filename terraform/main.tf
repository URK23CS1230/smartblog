# Phase 3: Infrastructure as Code using Terraform
# Provisions: Resource Group → Azure Container Registry → Azure Kubernetes Service

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.90"
    }
  }
}

provider "azurerm" {
  features {}
}

# ── Variables ────────────────────────────────────────────────
variable "resource_group_name" {
  default = "smartblog-rg"
}
variable "location" {
  default = "East US"
}
variable "acr_name" {
  default = "smartblogacr"   # Must be globally unique, all lowercase
}
variable "aks_cluster_name" {
  default = "smartblog-aks"
}
variable "node_count" {
  default = 1
}
variable "vm_size" {
  default = "Standard_B2s"   # Cost-effective for student projects
}

# ── Resource Group ───────────────────────────────────────────
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    project     = "SmartBlog"
    environment = "dev"
    subject     = "24CS2018-DevOps"
  }
}

# ── Azure Container Registry (ACR) ───────────────────────────
resource "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"          # Cheapest tier for dev/learning
  admin_enabled       = true

  tags = {
    project = "SmartBlog"
  }
}

# ── Azure Kubernetes Service (AKS) ───────────────────────────
resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_cluster_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = "smartblog"

  default_node_pool {
    name       = "default"
    node_count = var.node_count
    vm_size    = var.vm_size
  }

  identity {
    type = "SystemAssigned"
  }

  tags = {
    project     = "SmartBlog"
    environment = "dev"
  }
}

# Grant AKS permission to pull from ACR (no manual secret needed)
resource "azurerm_role_assignment" "aks_acr_pull" {
  principal_id                     = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
  role_definition_name             = "AcrPull"
  scope                            = azurerm_container_registry.acr.id
  skip_service_principal_aad_check = true
}

# ── Outputs ──────────────────────────────────────────────────
output "acr_login_server" {
  value       = azurerm_container_registry.acr.login_server
  description = "Use this as ACR_LOGIN_SERVER in GitHub Secrets"
}

output "acr_admin_username" {
  value       = azurerm_container_registry.acr.admin_username
  sensitive   = true
}

output "acr_admin_password" {
  value       = azurerm_container_registry.acr.admin_password
  sensitive   = true
}

output "aks_cluster_name" {
  value = azurerm_kubernetes_cluster.aks.name
}

output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "kube_config_command" {
  value       = "az aks get-credentials --resource-group ${var.resource_group_name} --name ${var.aks_cluster_name}"
  description = "Run this to configure kubectl"
}
