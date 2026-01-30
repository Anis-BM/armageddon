# Explanation: Outputs are your mission report—what got built and where to find it.
output "malgus_vpc_id" {
  value = aws_vpc.malgus_vpc01.id
}

output "malgus_public_subnet_ids" {
  value = aws_subnet.malgus_public_subnets[*].id
}

output "malgus_private_subnet_ids" {
  value = aws_subnet.malgus_private_subnets[*].id
}

output "malgus_ec2_instance_id" {
  value = aws_instance.malgus_ec201.id
}

output "malgus_rds_endpoint" {
  value = aws_db_instance.malgus_rds01.address
}

output "malgus_sns_topic_arn" {
  value = aws_sns_topic.malgus_sns_topic01.arn
}

output "malgus_log_group_name" {
  value = aws_cloudwatch_log_group.malgus_log_group08.name
}
