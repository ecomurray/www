terraform {
  cloud {
    organization = "ecomurray"
    workspaces { name = "www" }
  }
}

provider "aws" {
  region = "us-east-1"
}

locals {
  domain = "murray.eco"
}

module "cloudfront" {
  source = "./cloudfront"

  certificate_arn = aws_acm_certificate_validation.main.certificate_arn
  domain_s3       = aws_s3_bucket.main.bucket_regional_domain_name
  domain          = local.domain
}
