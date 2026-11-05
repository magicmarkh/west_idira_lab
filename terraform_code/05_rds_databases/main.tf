data "aws_caller_identity" "current" {}

# =====================================================================
# REMOTE STATE - Foundation Layer
# =====================================================================
data "terraform_remote_state" "foundation" {
  backend = "s3"

  config = {
    bucket = "mh-tf-west-lab"
    key    = "state/01_foundation.tfstate"
    region = "us-west-2"
  }
}

# =====================================================================
# DB SUBNET GROUP
# =====================================================================
module "db_subnet_group" {
  source             = "./db_subnet_group"
  team_name          = var.team_name
  private_subnet_ids = [data.terraform_remote_state.foundation.outputs.private_subnet_id, data.terraform_remote_state.foundation.outputs.public_subnet_id]
}

# =====================================================================
# RDS DATABASE
# =====================================================================
module "oracle" {
  source                 = "./rds/oracle"
  identifier             = "${var.team_name}-oracle"
  iScheduler             = var.iScheduler
  db_subnet_group_name   = module.db_subnet_group.db_subnet_group_name
  asset_owner_name       = var.asset_owner_name
  vpc_security_group_ids = [data.terraform_remote_state.foundation.outputs.oracle_target_sg_id]
}
