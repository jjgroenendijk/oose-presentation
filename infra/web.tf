# The plan is the "computer" the website runs on. Basic B1, Linux, about EUR 12 a month.
resource "azurerm_service_plan" "web" {
  name                = "asp-oose-terraform-demo"
  resource_group_name = azurerm_resource_group.demo.name
  location            = azurerm_resource_group.demo.location
  os_type             = "Linux"
  sku_name            = "B1"
}

# The resource type is the "class". This block is the "object".
resource "azurerm_linux_web_app" "site" {
  name                = "app-oose-greendyk"
  resource_group_name = azurerm_resource_group.demo.name
  location            = azurerm_resource_group.demo.location
  service_plan_id     = azurerm_service_plan.web.id
  https_only          = true

  # No passwords for uploads: the pipeline uses its Azure login.
  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false

  site_config {
    always_on        = false
    app_command_line = "gunicorn --chdir controller --bind=0.0.0.0:8000 app:app"
    application_stack {
      python_version = "3.13"
    }
  }

  # The app reads these as environment variables. psycopg uses the PG* ones to connect.
  app_settings = {
    SCM_DO_BUILD_DURING_DEPLOYMENT = "true" # install requirements.txt on upload
    PGHOST                         = azurerm_postgresql_flexible_server.db.fqdn
    PGDATABASE                     = azurerm_postgresql_flexible_server_database.trees.name
    PGUSER                         = azurerm_postgresql_flexible_server.db.administrator_login
    PGPASSWORD                     = random_password.db.result
    PGSSLMODE                      = "require"
  }

  tags = {
    course = "OOSE"
  }
}
