resource "azurerm_machine_learning_compute_instance" "this" {
  name                          = var.name
  machine_learning_workspace_id = var.workspace_id
  virtual_machine_size          = var.vm_size
  subnet_resource_id            = var.subnet_id
  node_public_ip_enabled        = false

  tags = var.tags
}
