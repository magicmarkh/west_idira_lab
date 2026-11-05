# =====================================================================
# DB SUBNET GROUP OUTPUTS
# =====================================================================
output "db_subnet_group_name" {
  description = "Name of the DB subnet group"
  value       = module.db_subnet_group.db_subnet_group_name
}

# =====================================================================
# RDS DATABASE OUTPUTS
# =====================================================================
output "oracle_endpoint" {
  description = "Oracle connection endpoint (plain listener)"
  value       = module.oracle.oracle_endpoint
}

output "oracle_ssl_port" {
  description = "Oracle TCPS listener port (used by SIA)"
  value       = module.oracle.oracle_ssl_port
}

output "oracle_generated_password" {
  description = "Generated master password for the Oracle instance"
  value       = module.oracle.oracle_generated_password
  sensitive   = true
}

# =====================================================================
# VAULTING OUTPUTS
# =====================================================================
output "oracle_safe_name" {
  description = "Safe holding the Oracle master credential"
  value       = module.oracle_safe.safe_name
}

output "oracle_vaulted_account_name" {
  description = "Vaulted Oracle master account name"
  value       = idsec_pcloud_account.oracle_master.name
}

output "oracle_sia_workspace_name" {
  description = "Name of the Oracle SIA database target"
  value       = idsec_sia_workspaces_db.oracle.name
}
