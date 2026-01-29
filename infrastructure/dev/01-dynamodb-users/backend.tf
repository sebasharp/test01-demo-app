terraform {
  backend "s3" {
    bucket = "lsg2403-tf-state"
    key    = "test01-demo-app/dev/dynamodb-users.tfstate"
    region = "us-east-1"
  }
}
