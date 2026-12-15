terraform {
  backend "s3" {
    key            = "lesson-8-9/platform.tfstate"
    region         = "us-west-2"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
