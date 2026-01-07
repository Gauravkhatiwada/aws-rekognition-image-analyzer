provider "aws" {
  region = "us-east-1"
}

resource "random_string" "suffix" {
  length  = 8
  upper   = false
  special = false
}

# ---------------------------
# S3 WEBSITE
# ---------------------------
resource "aws_s3_bucket" "web" {
  bucket = "rekognition-web-${random_string.suffix.result}"
}

resource "aws_s3_bucket_website_configuration" "site" {
  bucket = aws_s3_bucket.web.id
  index_document {
    suffix = "index.html"
  }
}

resource "aws_s3_bucket_ownership_controls" "own" {
  bucket = aws_s3_bucket.web.id
  rule {
    object_ownership = "ObjectWriter"
  }
}

resource "aws_s3_bucket_public_access_block" "public" {
  bucket = aws_s3_bucket.web.id
  block_public_acls   = false
  block_public_policy = true
  ignore_public_acls  = false
  restrict_public_buckets = false
}

# ---------------------------
# LAMBDA
# ---------------------------
data "archive_file" "zip" {
  type        = "zip"
  source_dir  = "${path.module}/lambda"
  output_path = "${path.module}/lambda.zip"
}

resource "aws_lambda_function" "api" {
  function_name = "image-analysis"
  filename      = data.archive_file.zip.output_path
  role          = "arn:aws:iam::422342336357:role/lambda"
  handler       = "app.lambda_handler"
  runtime       = "python3.9"
  timeout       = 30
  source_code_hash = data.archive_file.zip.output_base64sha256
}

resource "aws_lambda_function_url" "url" {
  function_name      = aws_lambda_function.api.function_name
  authorization_type = "NONE"
}

# ---------------------------
# RENDER HTML TEMPLATE
# ---------------------------
locals {
  rendered_html = templatefile(
    "${path.module}/index.html.tpl",
    {
      lambda_url = aws_lambda_function_url.url.function_url
    }
  )
}

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.web.bucket
  key          = "index.html"
  content      = local.rendered_html
  content_type = "text/html"
  acl          = "public-read"
}

# ---------------------------
# OUTPUT
# ---------------------------
output "website_url" {
  value = "http://${aws_s3_bucket.web.bucket}.s3-website-${aws_s3_bucket.web.region}.amazonaws.com"
}
