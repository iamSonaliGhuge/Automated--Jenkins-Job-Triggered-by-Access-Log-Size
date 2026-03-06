provider "aws" {
  region = "ap-south-1"
}

resource "aws_s3_bucket" "log_bucket" {
  bucket = "sonali-log-bucket-terraform"

  tags = {
    Name        = "LogBucket"
    Environment = "Dev"
  }
}