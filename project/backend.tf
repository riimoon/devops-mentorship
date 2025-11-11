terraform {
  backend "s3" {
    bucket = "Naz_bucket_for_project"
    key    = "tfstate"
    region = "us-east-1"
    dynamodb_table = "new_table"
    encrypt = true
  }

}
