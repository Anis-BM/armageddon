############################################
# Bonus B - Route53 (Hosted Zone + DNS records + ACM validation + ALIAS to ALB)
############################################
data "aws_route53_zone" "malgus_zone01" {
  name         = var.domain_name
  private_zone = false
}

data "aws_elb_service_account" "current" {}

locals {
  # Explanation: Chewbacca needs a home planet—Route53 hosted zone is your DNS territory.
  malgus_zone_name = var.domain_name

  # Explanation: Use either Terraform-managed zone or a pre-existing zone ID (students choose their destiny).
  #malgus_zone_id = var.manage_route53_in_terraform ? aws_route53_zone.malgus_zone01[0].zone_id : var.route53_hosted_zone_id
  malgus_zone_id = data.aws_route53_zone.malgus_zone01.zone_id

  # Explanation: This is the app address that will growl at the galaxy (app.chewbacca-growl.com).
  malgus_app_fqdn = "${var.app_subdomain}.${var.domain_name}"
}

############################################
# Hosted Zone (optional creation)
############################################

# Explanation: A hosted zone is like claiming Kashyyyk in DNS—names here become law across the galaxy.
# resource "aws_route53_zone" "malgus_zone01" {
#   count = var.manage_route53_in_terraform ? 1 : 0

#   name = local.malgus_zone_name

#   tags = {
#     Name = "${var.project_name}-zone01"
#   }
# }

############################################
# ACM DNS Validation Records
############################################

# Explanation: ACM asks “prove you own this planet”—DNS validation is Chewbacca roaring in the right place.
resource "aws_route53_record" "malgus_acm_validation_records01" {
  for_each = var.certificate_validation_method == "DNS" ? {
    for dvo in aws_acm_certificate.malgus_acm_cert01.domain_validation_options :
    dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  } : {}

  zone_id = local.malgus_zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60

  records = [each.value.record]
}

# Explanation: This ties the “proof record” back to ACM—Chewbacca gets his green checkmark for TLS.
resource "aws_acm_certificate_validation" "malgus_acm_validation01_dns_bonus" {
  count = var.certificate_validation_method == "DNS" ? 1 : 0

  certificate_arn = aws_acm_certificate.malgus_acm_cert01.arn

  validation_record_fqdns = [
    for r in aws_route53_record.malgus_acm_validation_records01 : r.fqdn
  ]
}


resource "aws_route53_record" "app_alias" {
  zone_id = local.malgus_zone_id
  name    = local.malgus_app_fqdn
  type    = "A"

  alias {
    name                   = aws_lb.malgus_alb01.dns_name
    zone_id                = aws_lb.malgus_alb01.zone_id
    evaluate_target_health = true
  }
}


############################################
# Apex ALIAS record: beanpieheaven.com -> ALB
############################################

resource "aws_route53_record" "malgus_apex_alias01" {
  zone_id = local.malgus_zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_lb.malgus_alb01.dns_name
    zone_id                = aws_lb.malgus_alb01.zone_id
    evaluate_target_health = true
  }
}


#############################################
#  ALB Logs to S3
#############################################

resource "aws_s3_bucket" "malgus_alb_logs_bucket66" {
  bucket        = "${var.project_name}-${data.aws_caller_identity.malgus_clan01.account_id}"
  force_destroy = true

  tags = {
    Name = "${var.project_name}-alb-access-logs"
  }
}


resource "aws_s3_bucket_public_access_block" "malgus_alb_logs_pab01" {
  bucket = aws_s3_bucket.malgus_alb_logs_bucket66.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}




resource "aws_s3_bucket_policy" "malgus_alb_logs_policy01" {
  bucket = aws_s3_bucket.malgus_alb_logs_bucket66.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = data.aws_elb_service_account.current.arn
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.malgus_alb_logs_bucket66.arn}/*"
      }
    ]
  })
}

