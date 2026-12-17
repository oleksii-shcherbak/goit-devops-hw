terraform {
  backend "s3" {
    key            = "final-project/platform.tfstate"
    region         = "us-west-2"
    dynamodb_table = "final-devops-locks"
    encrypt        = true
  }
}
