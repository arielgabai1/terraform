terraform {
  backend "s3" {
    bucket = "arielgabai-tf-state"
    key = "tf-right/terraform.tfstate"
    region = "ap-south-1"
    encrypt = true
    dynamodb_table = "terraform-locks"
  }
}
