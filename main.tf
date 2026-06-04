terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}   
provider "aws" {
  region = "us-east-1"
}

# resource "aws_s3_bucket" "my_bucket" {
#   bucket = var.bucket_name[terraform.workspace]     
# }   

# resource "aws_dynamodb_table" "my_table" {
#   name         = "remote-state-lock-table"
#   billing_mode = "PAY_PER_REQUEST"
#   hash_key     = "LockID"

#   attribute {
#     name = "LockID"
#     type = "S"
#   }
# }       

resource "aws_iam_user" "team_users" {
  for_each = var.iam_team
  name     = each.key

  tags = {
    Department = each.value
    ManagedBy  = "Terraform"
  }
}


resource "aws_iam_user_login_profile" "team_passwords" {
  for_each        = var.iam_team
  user            = aws_iam_user.team_users[each.key].name
  password_length = 16
  
  
  password_reset_required = true
}

resource "aws_iam_group" "infra_group" {
  name = "Cloud-Infrastructure-Group"
}

resource "aws_iam_group" "netops_group" {
  name = "Network-Operations-Group"
}

resource "aws_iam_group" "security_group" {
  name = "Security-Audit-Group"
}


resource "aws_iam_user_group_membership" "assign_infra" {
  for_each = { for name, dept in var.iam_team : name => dept if dept == "Cloud-Infrastructure" }
  user     = aws_iam_user.team_users[each.key].name
  groups   = [aws_iam_group.infra_group.name]
}

resource "aws_iam_user_group_membership" "assign_netops" {
  for_each = { for name, dept in var.iam_team : name => dept if dept == "Network-Operations" }
  user     = aws_iam_user.team_users[each.key].name
  groups   = [aws_iam_group.netops_group.name]
}

resource "aws_iam_user_group_membership" "assign_security" {
  for_each = { for name, dept in var.iam_team : name => dept if dept == "Security-Audit" }
  user     = aws_iam_user.team_users[each.key].name
  groups   = [aws_iam_group.security_group.name]
}

# Fetch official AWS Managed Policies dynamically
data "aws_iam_policy" "administrator_access" {
  arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

data "aws_iam_policy" "network_access" {
  arn = "arn:aws:iam::aws:policy/AmazonVPCFullAccess" # This is the valid policy for network/VPC management
}

data "aws_iam_policy" "security_audit" {
  arn = "arn:aws:iam::aws:policy/SecurityAudit"
}

resource "aws_iam_group_policy_attachment" "infra_admin_attach" {
  group      = aws_iam_group.infra_group.name
  policy_arn = data.aws_iam_policy.administrator_access.arn
}


resource "aws_iam_group_policy_attachment" "netops_admin_attach" {
  group      = aws_iam_group.netops_group.name
  policy_arn = data.aws_iam_policy.network_access.arn
}


resource "aws_iam_group_policy_attachment" "security_audit_attach" {
  group      = aws_iam_group.security_group.name
  policy_arn = data.aws_iam_policy.security_audit.arn
}