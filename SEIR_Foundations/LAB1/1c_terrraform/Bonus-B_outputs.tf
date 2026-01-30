# Explanation: Outputs are the mission coordinates — where to point your browser and your blasters.
output "malgus_alb_dns_name" {
  value = aws_lb.malgus_alb01.dns_name
}

output "malgus_app_fqdn" {
  value = "${var.app_subdomain}.${var.domain_name}"
}

output "malgus_target_group_arn" {
  value = aws_lb_target_group.malgus_tg01.arn
}

output "malgus_acm_cert_arn" {
  value = aws_acm_certificate.malgus_acm_cert01.arn
}

output "malgus_waf_arn" {
  value = var.enable_waf ? aws_wafv2_web_acl.malgus_waf01[0].arn : null
}

output "malgus_dashboard_name" {
  value = aws_cloudwatch_dashboard.malgus_dashboard01.dashboard_name
}

output "malgus_apex_url_https" {
  value = "https://${var.domain_name}"
}

output "malgus_alb_logs_bucket_name" {
  value = var.enable_alb_access_logs ? aws_s3_bucket.malgus_alb_logs_bucket66.bucket : null
}


output "malgus_waf_log_destination" {
  value = var.waf_log_destination
}

output "malgus_waf_firehose_name" {
  value = var.waf_log_destination == "firehose" ? aws_kinesis_firehose_delivery_stream.malgus_waf_firehose01[0].name : null
}