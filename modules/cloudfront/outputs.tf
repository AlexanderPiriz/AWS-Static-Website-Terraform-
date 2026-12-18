output "cloudfront_domain_name" {
    description = "The domain name assigned to the CloudFront distribution" 
value           = aws_cloudfront_distribution.cdn.domain_name
}   

output "cloudfront_hosted_zone_id" {
    description = "The hosted zone ID for cloudfront distribution, used by Route53 alias"
        value   = aws_cloudfront_distribution.cdn.hosted_zone_id
}