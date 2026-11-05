# =====================================================================
# Idira SIA database target - Oracle
#
# Registers the RDS Oracle instance as an SIA DB workspace so users connect
# through the connector with Zero Standing Privileges:
#   1. Upload the regional RDS CA bundle so SIA can validate the TCPS
#      server certificate (skipped when certificate validation is off).
#   2. Point a "pam" strong account at the vaulted master credential
#      (vault.tf). SIA uses it to create/drop ephemeral users per session,
#      so SIA must be a member of the Oracle safe with retrieve/use rights.
#   3. Create the DB workspace on the TCPS listener using local ephemeral
#      users.
# =====================================================================

data "http" "rds_ca_bundle" {
  count = var.oracle_sia_certificate_validation ? 1 : 0
  url   = "https://truststore.pki.rds.amazonaws.com/${var.region}/${var.region}-bundle.pem"
}

resource "idsec_sia_certificate" "rds_ca" {
  count            = var.oracle_sia_certificate_validation ? 1 : 0
  cert_name        = "${var.team_name}-rds-ca-${var.region}"
  cert_description = "AWS RDS CA bundle for ${var.region} (validates Oracle TCPS)"
  cert_type        = "PEM"
  certificate_body = data.http.rds_ca_bundle[0].response_body
}

resource "idsec_sia_db_strong_accounts" "oracle" {
  store_type   = "pam"
  name         = "${var.team_name}-oracle-strong"
  safe         = module.oracle_safe.safe_name
  account_name = idsec_pcloud_account.oracle_master.name
}

resource "idsec_sia_workspaces_db" "oracle" {
  name                        = "${var.team_name}-oracle"
  provider_engine             = "oracle-aws-rds"
  platform                    = "AWS"
  region                      = var.region
  read_write_endpoint         = module.oracle.oracle_address
  port                        = module.oracle.oracle_ssl_port
  services                    = [module.oracle.oracle_db_name]
  configured_auth_method_type = "local_ephemeral_user"
  secret_id                   = idsec_sia_db_strong_accounts.oracle.strong_account_id

  enable_certificate_validation = var.oracle_sia_certificate_validation
  certificate                   = var.oracle_sia_certificate_validation ? idsec_sia_certificate.rds_ca[0].certificate_id : null
}
