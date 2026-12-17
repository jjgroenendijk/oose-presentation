# Rehearse the Azure demo

Run `presentations/terraform/demo/demo.sh` end to end against the Azure subscription that will
be used in the session. Check that destroy leaves nothing behind:
`az group exists --name rg-oose-terraform-demo` returns `false`.

Done when a full live run works twice in a row.
