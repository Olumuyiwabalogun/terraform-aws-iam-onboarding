terraform {
  backend "s3" {
    bucket         = "state-bk-1234567890"
    key            = "dev/multi-az-vpc.tfstate"
    region         = "us-east-1"
    dynamodb_table = "remote-state-lock-table"
    encrypt        = true
  }
}