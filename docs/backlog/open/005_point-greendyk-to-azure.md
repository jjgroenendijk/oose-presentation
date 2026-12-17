# Point greendyk.com to Azure

By hand at mijn.host, for `greendyk.com`:

- Add TXT `asuid` with the value from `terraform -chdir=infra output -json dns_records`.
- Delete the four GitHub Pages `A` records and the four `AAAA` records on `@`.
- Add one `A` record on `@` to the web app IP: `dig +short app-oose-greendyk.azurewebsites.net`.
- Keep the `MS=` TXT record.

Then set `custom_domain_enabled = true` in `infra/main.tf` and merge it to `main`. The
pipeline binds the domain and creates the free certificate. Done when https://greendyk.com
shows the app with a valid certificate.
