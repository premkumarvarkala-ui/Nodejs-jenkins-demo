
resource "aws_s3_bucket" "my_bucket" {
  bucket = "premkumar-demo-s3-bucket"

  tags = {
    Name        = "premkumar-demo-s3-bucket"
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}
