output "oracle_generated_password" {
  value     = random_password.oracle_admin_password.result
  sensitive = true
}

output "oracle_address" {
  description = "Hostname of the Oracle instance (no port)"
  value       = aws_db_instance.oracle.address
}

output "oracle_endpoint" {
  description = "Connection endpoint of the Oracle instance (host:port, plain listener)"
  value       = aws_db_instance.oracle.endpoint
}

output "oracle_port" {
  description = "Plain listener port of the Oracle instance"
  value       = aws_db_instance.oracle.port
}

output "oracle_ssl_port" {
  description = "TCPS listener port of the Oracle instance"
  value       = var.ssl_port
}

output "oracle_db_name" {
  description = "Oracle DB / service name"
  value       = aws_db_instance.oracle.db_name
}

output "oracle_username" {
  description = "Master username of the Oracle instance"
  value       = aws_db_instance.oracle.username
}
