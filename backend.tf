terraform {
  backend "s3" {
    bucket         = "natera-dvtl815-github-poc-state"
    key            = "resources/terraform.tfstate"
    region         = "us-west-2"
    dynamodb_table = "dvtl815-github-poc-locks"
    encrypt        = true
  }
}
