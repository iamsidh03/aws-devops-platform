resource "aws_db_subnet_group" "this" {
  name        = local.name
  description = "Private subnets for ${local.name} PostgreSQL"
  subnet_ids  = local.cluster.private_subnets
}

resource "aws_security_group" "db" {
  name        = "${local.name}-db"
  description = "PostgreSQL, reachable only from EKS nodes"
  vpc_id      = local.cluster.vpc_id
}

# Pods use VPC IPs on the node ENIs, so "from the node security group" = "from cluster workloads"
resource "aws_vpc_security_group_ingress_rule" "db_from_nodes" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = local.cluster.node_security_group_id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  description                  = "PostgreSQL from EKS nodes"
}

resource "aws_db_instance" "this" {
  identifier     = local.name
  engine         = "postgres"
  engine_version = var.postgres_major_version
  instance_class = var.db_instance_class

  allocated_storage = var.db_allocated_storage_gb
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "tasks"
  username = "tasks"
  # AWS generates the password and keeps it in Secrets Manager; it never appears in Terraform state or Git
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false
  multi_az               = var.db_multi_az

  backup_retention_period    = var.db_backup_retention_days
  backup_window              = "20:00-20:30"         # UTC = 01:30 IST
  maintenance_window         = "sun:21:00-sun:21:30" # UTC, after the backup window
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]

  deletion_protection       = var.db_deletion_protection
  skip_final_snapshot       = false
  final_snapshot_identifier = "${local.name}-final"
}
