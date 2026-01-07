provider "aws" {
  region = "us-east-1"
}

# Random suffix for unique bucket name
resource "random_string" "bucket_suffix" {
  length  = 8
  special = false
  upper   = false
}

# S3 Bucket for static website
resource "aws_s3_bucket" "website_bucket" {
  bucket = "secure-app-bucket-${random_string.bucket_suffix.result}"
}

# Enable website hosting
resource "aws_s3_bucket_website_configuration" "website_config" {
  bucket = aws_s3_bucket.website_bucket.id

  index_document {
    suffix = "index.html"
  }
}

# Enable ACLs (required for public-read on objects)
resource "aws_s3_bucket_ownership_controls" "ownership" {
  bucket = aws_s3_bucket.website_bucket.id

  rule {
    object_ownership = "ObjectWriter"  # Allows ACLs to work
  }
}

# Relax public access block settings to allow public objects via ACL
resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket = aws_s3_bucket.website_bucket.id

  block_public_acls       = false
  block_public_policy     = true   # We don't use bucket policy
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Lambda zip package
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/lambda"
  output_path = "${path.module}/lambda.zip"
}

# Lambda function using your existing role named "lambda"
resource "aws_lambda_function" "backend" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "image_analysis_lambda"
  role             = "arn:aws:iam::422342336357:role/lambda"  # Your existing role
  handler          = "app.lambda_handler"
  runtime          = "python3.9"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  timeout = 30
}

# Lambda Function URL - direct HTTPS endpoint (no API Gateway needed)
resource "aws_lambda_function_url" "backend_url" {
  function_name      = aws_lambda_function.backend.function_name
  authorization_type = "NONE"  # Public access (good for demo/sandbox)
}

# Outputs
output "website_url" {
  value = "http://${aws_s3_bucket.website_bucket.bucket}.s3-website-${aws_s3_bucket.website_bucket.region}.amazonaws.com"
  description = "Open this URL in browser to access your web app"
}

output "lambda_function_url" {
  value = aws_lambda_function_url.backend_url.function_url
  description = "Lambda direct URL - use this in your index.html JavaScript"
}
