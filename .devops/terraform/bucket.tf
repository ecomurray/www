resource "aws_s3_bucket" "main" {
  bucket = "eco.murray.www"
}

resource "aws_s3_bucket_public_access_block" "main" {
  bucket                  = aws_s3_bucket.main.bucket
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

module "files" {
  source   = "hashicorp/dir/template"
  base_dir = "/tmp/www.murray.eco"
}

resource "aws_s3_object" "main" {
  bucket   = aws_s3_bucket.main.bucket
  for_each = module.files.files

  key     = each.key
  source  = each.value.source_path
  content = each.value.content

  etag         = each.value.digests.md5
  content_type = each.value.content_type
  # https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Expiration.html#ExpirationDownloadDist
  cache_control = "max-age=0,s-maxage=31536000"
}

resource "aws_s3_bucket_website_configuration" "main" {
  bucket = aws_s3_bucket.main.bucket

  index_document { suffix = "index.html" }
  error_document { key = "index.html" }
}

data "aws_iam_policy_document" "cloudfront_access" {
  statement {
    sid     = "AllowCloudFrontServicePrincipalReadOnly"
    actions = ["s3:GetObject"]

    resources = [
      "${aws_s3_bucket.main.arn}",
      "${aws_s3_bucket.main.arn}/*"
    ]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [module.cloudfront.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "main" {
  policy = data.aws_iam_policy_document.cloudfront_access.json
  bucket = aws_s3_bucket.main.id
}
