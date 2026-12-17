terraform {
  backend "s3" {
    key            = "final-project/terraform.tfstate"
    region         = "us-west-2"
    dynamodb_table = "final-devops-locks"
    encrypt        = true
  }
}
