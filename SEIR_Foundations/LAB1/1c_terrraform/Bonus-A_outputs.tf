#Bonus-A outputs (append to outputs.tf)

# Explanation: These outputs prove Chewbacca built private hyperspace lanes (endpoints) instead of public chaos.
output "malgus_vpce_ssm_id" {
  value = aws_vpc_endpoint.vpce_ssm01.id
}

output "malgus_vpce_logs_id" {
  value = aws_vpc_endpoint.vpce_logs01.id
}

output "malgus_vpce_secrets_id" {
  value = aws_vpc_endpoint.vpce_secrets01.id
}

output "malgus_vpce_s3_id" {
  value = aws_vpc_endpoint.vpce_s3_GW.id
}

output "malgus_private_ec2_instance_id_bonus" {
  value = aws_instance.malgus_ec201_private_bonus.id
}