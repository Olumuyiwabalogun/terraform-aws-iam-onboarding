variable "bucket_name" {
  type        = map(string)
  description = "A map of bucket names per workspace environment"
  
  default = {
    default = "state-bk-default-1234567890"
    dev     = "state-bk-dev-1234567890"
    prod    = "state-bk-prod-1234567890"
  }
}
 variable "iam_user_name" {
  type        = string
  description = "The name of the IAM user to create"
  default     = "terraform-user"
}

variable "iam_team" {
  type        = map(string)
  description = "A map of team members and their corporate departments"
  default = {
    "muyiwa" = "Cloud-Infrastructure"
    "chidi"     = "Network-Operations"
    "tunde"     = "Security-Audit"
  }
}