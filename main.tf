terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
    backend "s3" {
    bucket       = "alexbuildcloud-tfstate"
    key          = "static-site/terraform.tfstate"
    region       = "ap-southeast-2"
    use_lockfile = true
    encrypt      = true
  }
}

provider "aws" {
  region = "ap-southeast-2"
}

#-----------------------------
# S3 Bucket for the website
#-----------------------------
module "s3_static_site" {
  source      = "./modules/s3-static-site"
  bucket_name = "alexbuildcloud-site"
}

#-----------------------------
# CloudFront (serves the site over HTTPS)
#-----------------------------
module "cloudfront" {
  source                         = "./modules/cloudfront"
  bucket_name                    = module.s3_static_site.bucket_name
  bucket_arn                     = module.s3_static_site.bucket_arn
  s3_bucket_regional_domain_name = module.s3_static_site.bucket_regional_domain_name
  domain_name                    = var.domain_name
  certificate_arn                = module.acm.certificate_arn 
}

module "route53" {
    source      = "./modules/route53"
    domain_name = "alexanderpiriz.tech"
}

module "acm" {
    source      = "./modules/acm"
    domain_name = var.domain_name
    hosted_zone_id = module.route53.hosted_zone_id
}

#-----------------------------
# DNS record: points the domain at CloudFront
#-----------------------------
resource "aws_route53_record" "site" {
  zone_id = module.route53.hosted_zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = module.cloudfront.cloudfront_domain_name
    zone_id                = module.cloudfront.cloudfront_hosted_zone_id
    evaluate_target_health = false
  }
}