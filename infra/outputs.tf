output "web_app_name" {
  value = azurerm_linux_web_app.site.name
}

output "url" {
  description = "Azure's own address of the website"
  value       = "https://${azurerm_linux_web_app.site.default_hostname}"
}
