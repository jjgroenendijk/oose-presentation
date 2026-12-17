# The database layer: a small PostgreSQL server, about EUR 15 a month.
resource "random_password" "db" {
  length  = 32
  special = false
}

resource "azurerm_postgresql_flexible_server" "db" {
  name                          = "psql-oose-greendyk-1"
  resource_group_name           = azurerm_resource_group.demo.name
  location                      = azurerm_resource_group.demo.location
  version                       = "16"
  sku_name                      = "B_Standard_B1ms"
  storage_mb                    = 32768
  administrator_login           = "treeadmin"
  administrator_password        = random_password.db.result
  public_network_access_enabled = true
  zone                          = "1" # pinned: Azure often has no capacity for B1ms

  tags = {
    course = "OOSE"
  }
}

resource "azurerm_postgresql_flexible_server_database" "trees" {
  name      = "trees"
  server_id = azurerm_postgresql_flexible_server.db.id
}

# 0.0.0.0 means "allow Azure services", so the web app can reach the database.
resource "azurerm_postgresql_flexible_server_firewall_rule" "azure" {
  name             = "allow-azure-services"
  server_id        = azurerm_postgresql_flexible_server.db.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}
