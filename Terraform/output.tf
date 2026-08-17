output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "app_name" {
    value = azurerm_linux_web_app.main.name
}

output "acr_name" {
    value = azurerm_container_registry.acr.name
}

output "acr_login_server" {
    value = azurerm_container_registry.acr.login_server
}
