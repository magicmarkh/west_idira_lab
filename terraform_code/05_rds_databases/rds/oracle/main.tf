resource "random_password" "oracle_admin_password" {
  length = 20
  # Alphanumeric only: Oracle treats special characters as identifier syntax
  # unless the password is double-quoted, which trips up CPM rotation and the
  # SIA ephemeral-user provisioning that logs in as this account.
  special = false
}

data "aws_rds_engine_version" "oracle_se2_latest" {
  engine  = "oracle-se2"
  version = var.major_engine_version
  latest  = true
}

# ---------------------------------------------------------------------
# TCPS for Idira SIA
#
# The SSL option adds a TLS listener on var.ssl_port alongside the plain 1521
# listener. TLS 1.2 only, ECDHE-RSA AES-GCM preferred, with RSA AES-256-GCM as
# a fallback for older clients. Native network encryption is left off: it
# can't be layered on top of TCPS and SIA negotiates TLS.
# ---------------------------------------------------------------------
resource "aws_db_option_group" "oracle_ssl" {
  name                     = "${var.identifier}-ssl"
  option_group_description = "TCPS (TLS 1.2) for Idira SIA"
  engine_name              = "oracle-se2"
  major_engine_version     = var.major_engine_version

  option {
    option_name                    = "SSL"
    port                           = var.ssl_port
    vpc_security_group_memberships = var.vpc_security_group_ids

    option_settings {
      name  = "SQLNET.SSL_VERSION"
      value = "1.2"
    }

    option_settings {
      name  = "SQLNET.CIPHER_SUITE"
      value = join(",", var.ssl_cipher_suites)
    }

    option_settings {
      name  = "FIPS.SSLFIPS_140"
      value = "FALSE"
    }
  }

  # An option group can't be deleted while an instance still references it.
  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name    = "${var.identifier}-ssl"
    I_Owner = var.asset_owner_name
  }
}

resource "aws_db_instance" "oracle" {
  identifier             = var.identifier
  engine                 = "oracle-se2"
  engine_version         = data.aws_rds_engine_version.oracle_se2_latest.version
  license_model          = "license-included"
  instance_class         = var.instance_class
  allocated_storage      = var.allocated_storage
  storage_type           = "gp3"
  storage_encrypted      = true
  db_name                = var.db_name
  username               = var.username
  password               = random_password.oracle_admin_password.result
  port                   = var.port
  option_group_name      = aws_db_option_group.oracle_ssl.name
  ca_cert_identifier     = var.ca_cert_identifier
  db_subnet_group_name   = var.db_subnet_group_name
  vpc_security_group_ids = var.vpc_security_group_ids

  publicly_accessible     = var.publicly_accessible
  multi_az                = false
  skip_final_snapshot     = true
  deletion_protection     = var.deletion_protection
  backup_retention_period = var.backup_retention

  tags = {
    Name                 = var.identifier
    I_Owner              = var.asset_owner_name
    I_Purpose            = "Murphys Lab Oracle Target"
    CA_iScheduler        = var.iScheduler
    CA_iSchedulerControl = "yes"
  }

  # The engine version data source tracks the newest 19c release update. Without
  # this, every new RU AWS publishes would show up as an in-place upgrade on the
  # next plan.
  lifecycle {
    ignore_changes = [engine_version]
  }
}
