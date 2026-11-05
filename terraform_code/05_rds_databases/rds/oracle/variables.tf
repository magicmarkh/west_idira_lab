variable "asset_owner_name" {}
variable "iScheduler" {}

variable "identifier" {
  description = "The DB instance identifier"
  type        = string
}

variable "major_engine_version" {
  description = "Oracle major version (used for both the engine version lookup and the option group)"
  type        = string
  default     = "19"
}

variable "instance_class" {
  description = "Instance type - Oracle has no Graviton support; db.t3.medium is a small SE2 footprint with 4 GB RAM"
  type        = string
  default     = "db.t3.medium"
}

variable "allocated_storage" {
  description = "DB storage in GB - minimum 20GB for Oracle"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Oracle DB name / service name (max 8 alphanumeric characters)"
  type        = string
  default     = "ORCL"
}

variable "username" {
  description = "Master username"
  type        = string
  default     = "admin"
}

variable "port" {
  description = "Plain (non-TLS) Oracle listener port"
  type        = number
  default     = 1521
}

variable "ssl_port" {
  description = "TCPS listener port added by the SSL option"
  type        = number
  default     = 2484
}

variable "ssl_cipher_suites" {
  description = "Cipher suites for SQLNET.CIPHER_SUITE, in preference order"
  type        = list(string)
  default = [
    "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384",
    "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256",
    "SSL_RSA_WITH_AES_256_GCM_SHA384",
  ]
}

variable "ca_cert_identifier" {
  description = "RDS CA that signs the TCPS server certificate (must match the CA bundle uploaded to SIA)"
  type        = string
  default     = "rds-ca-rsa2048-g1"
}

variable "db_subnet_group_name" {
  description = "DB subnet group"
  type        = string
}

variable "vpc_security_group_ids" {
  description = "List of security group IDs (also attached to the SSL option)"
  type        = list(string)
}

variable "publicly_accessible" {
  description = "Whether the DB is publicly accessible"
  type        = bool
  default     = false
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = false
}

variable "backup_retention" {
  description = "Backup retention period in days"
  type        = number
  default     = 1
}
