# A box that holds everything for this demo.
resource "azurerm_resource_group" "demo" {
  name     = "rg-oose-terraform-demo"
  location = "polandcentral"

  tags = {
    course     = "OOSE"
    managed_by = "terraform"
  }
}
