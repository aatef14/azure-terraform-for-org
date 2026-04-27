terraform {
  backend "azurerm" {
    resource_group_name  = "rg-qe-terraform-codetest"
    storage_account_name = "stqetfstate"
    container_name       = "template-iac-terraform"
    key                  = "template-iac-terraform/terraform.tfstate"
  }
}