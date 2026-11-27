
terraform {
  backend "s3" {
    bucket       = "skkuding-tfstate-551368332087-apne2"
    key          = "terraform.tfstate"
    region       = "ap-northeast-2"
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-northeast-2"
}

resource "aws_s3_bucket" "frontend" {
  bucket_prefix = "skkuding-terraform-"

  tags = {
    Name = "skkuding-terraform-practice"
  }
}

resource "aws_s3_bucket_website_configuration" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.frontend.id
  key          = "index.html"
  source       = "${path.module}/index.html"
  etag         = filemd5("${path.module}/index.html")
  content_type = "text/html"
}

resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_policy     = false
  restrict_public_buckets = false
}


resource "aws_s3_bucket_policy" "frontend" { # bucket policy 관리 리소스
  bucket = aws_s3_bucket.frontend.id

  policy = jsonencode({ # HCL로 작성한 객체를 json 형식으로 변환하는 함수
    Version = "2012-10-17"

    Statement = [
      {
        Sid       = "PublicReadGetObject"             #statement 구분용 ID
        Effect    = "Allow"                           # 권한 "부여"
        Principal = "*"                               # 누구에게?
        Action    = "s3:GetObject"                    #허용할 action
        Resource  = "${aws_s3_bucket.frontend.arn}/*" #어떤 객체에 대해 권한을 허용할 것인가?
      }
    ]
  })

  depends_on = [
    aws_s3_bucket_public_access_block.frontend #리소스 실행 순서 지정
  ]
}

output "website_endpoint" {
  value = aws_s3_bucket_website_configuration.frontend.website_endpoint
}