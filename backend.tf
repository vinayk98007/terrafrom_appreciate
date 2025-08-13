terraform {
  backend "s3" {
    bucket         = "my-tfstate-bucket-ecs-loki"
    key            = "state/ecs-loki/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "my-tfstate-lock"
    encrypt        = true
  }
}
