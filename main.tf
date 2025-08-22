terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.9.0"
    }
    random = {
      source = "hashicorp/random"
      version = "3.7.2"
    }
  }
}

provider "aws" {
    region = "eu-north-1"
  
}
resource "random_id" "rand" {
    byte_length = 4
  
}
resource "aws_s3_bucket" "my-bucket" {
  bucket = "my-bucket${random_id.rand.hex}"
}

resource "aws_s3_bucket_versioning" "bucket-version" {
    bucket = aws_s3_bucket.my-bucket.id
    versioning_configuration {
        status = "Enabled"
      
    }
  
}

resource "aws_s3_object" "object-in-bucket" {
    bucket = aws_s3_bucket.my-bucket.id
    source = "./index.html"
    key = "index.html"
  
}

resource "aws_s3_bucket_server_side_encryption_configuration" "example" {
  bucket = aws_s3_bucket.my-bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Allow public policies for this bucket
resource "aws_s3_bucket_public_access_block" "allow_public" {
  bucket                  = aws_s3_bucket.my-bucket.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Make bucket public (only for website hosting)
resource "aws_s3_bucket_policy" "public_policy" {
  bucket = aws_s3_bucket.my-bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = ["s3:GetObject"]
        Resource  = ["${aws_s3_bucket.my-bucket.arn}/*"]
      }
    ]
  })
  depends_on = [aws_s3_bucket_public_access_block.allow_public]
}


# Outputs
output "bucket_name" {
  value = aws_s3_bucket.my-bucket.bucket
}

output "bucket_arn" {
  value = aws_s3_bucket.my-bucket.arn
}

#output "website_endpoint" {
 # value = aws_s3_bucket_website_configuration.website.website_endpoint
#}