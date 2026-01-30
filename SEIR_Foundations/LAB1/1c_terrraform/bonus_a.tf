############################################
# Bonus A - Data + Locals
############################################

# Explanation: Chewbacca wants to know “who am I in this galaxy?” so ARNs can be scoped properly.
data "aws_caller_identity" "malgus_clan01" {}

# Explanation: Region matters—hyperspace lanes change per sector.
data "aws_region" "malgus_territory01" {}

locals {
  # Explanation: Name prefix is the roar that echoes through every tag.
  malgus_prefix = var.project_name

  # TODO: Students should lock this down after apply using the real secret ARN from outputs/state
  # Wildcard used to allow for Secrets Manager suffix rotation
  malgus_secret_arn_guess = "arn:aws:secretsmanager:${data.aws_region.malgus_territory01.region}:${data.aws_caller_identity.malgus_clan01.account_id}:secret:${local.malgus_prefix}/rds/mysql8*"
}

############################################
# Security Group for Bounus Private EC2
############################################

# Explanation: EC2 SG is Chewbacca’s bodyguard—only let in what you mean to.
resource "aws_security_group" "malgus_ec2_sg02" {
  name        = "${local.name_prefix}-ec2-sg02"
  description = "EC2 app security group"
  vpc_id      = aws_vpc.malgus_vpc01.id

  # TODO: student adds inbound rules (HTTP 80, SSH 22 from their IP)

  ingress {
    description     = "app_page"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.malgus_alb_sg01.id]
  }

  # TODO: student ensures outbound allows DB port to RDS SG (or allow all outbound)

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name_prefix}-ec2-sg02"
  }
}

############################################
# Move EC2 into PRIVATE subnet (no public IP)
############################################

# Explanation: Chewbacca hates exposure—private subnets keep your compute off the public holonet.
resource "aws_instance" "malgus_ec201_private_bonus" {
  ami                    = var.ec2_ami_id
  instance_type          = var.ec2_instance_type
  subnet_id              = aws_subnet.malgus_private_subnets[0].id
  vpc_security_group_ids = [aws_security_group.malgus_ec2_sg02.id]
  iam_instance_profile   = aws_iam_instance_profile.malgus_instance_profile01.name

  # TODO: Students should remove/disable SSH inbound rules entirely and rely on SSM.
  # TODO: Students add user_data that installs app + CW agent; for true hard mode use a baked AMI.

  user_data = templatefile("${path.module}/user_data.sh.tpl", {
    secret_id      = aws_secretsmanager_secret.malgus_db_secret01.name
    log_group_name = aws_cloudwatch_log_group.malgus_log_group08.name
  })

  tags = {
    Name = "${local.malgus_prefix}-ec201-private"
  }
}

############################################
# Security Group for VPC Interface Endpoints
############################################

# Explanation: Even endpoints need guards—Chewbacca posts a Wookiee at every airlock.
resource "aws_security_group" "malgus_vpce_sg" {
  name        = "${local.malgus_prefix}-vpce-sg"
  description = "SG for VPC Interface Endpoints"
  vpc_id      = aws_vpc.malgus_vpc01.id

  # TODO: Students must allow inbound 443 FROM the EC2 SG (or VPC CIDR) to endpoints.
  # NOTE: Interface endpoints ENIs receive traffic on 443.

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.malgus_vpc01.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name_prefix}-vpce-sg"
  }
}

############################################
# VPC Endpoint - S3 (Gateway)
############################################

# Explanation: S3 is the supply depot—without this, your private world starves (updates, artifacts, logs).
resource "aws_vpc_endpoint" "vpce_s3_GW" {
  vpc_id            = aws_vpc.malgus_vpc01.id
  service_name      = "com.amazonaws.${data.aws_region.malgus_territory01.region}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [aws_route_table.malgus_private_rt01.id]

  tags = {
    Name = "${local.malgus_prefix}-vpce-s3-gw01"
  }
}

############################################
# VPC Endpoints - SSM (Interface)
############################################

# Explanation: SSM is your Force choke—remote control without SSH, and nobody sees your keys.
resource "aws_vpc_endpoint" "vpce_ssm01" {
  vpc_id              = aws_vpc.malgus_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.malgus_territory01.region}.ssm"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = aws_subnet.malgus_private_subnets[*].id
  security_group_ids = [aws_security_group.malgus_vpce_sg.id]

  tags = {
    Name = "${local.malgus_prefix}-vpce-ssm01"
  }
}

# Explanation: ec2messages is the Wookiee messenger—SSM sessions won’t work without it.
resource "aws_vpc_endpoint" "vpce_ec2messages01" {
  vpc_id              = aws_vpc.malgus_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.malgus_territory01.region}.ec2messages"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = aws_subnet.malgus_private_subnets[*].id
  security_group_ids = [aws_security_group.malgus_vpce_sg.id]

  tags = {
    Name = "${local.malgus_prefix}-vpce-ec2messages01"
  }
}


# Explanation: ssmmessages is the holonet channel—Session Manager needs it to talk back.
resource "aws_vpc_endpoint" "vpce_ssmmessages01" {
  vpc_id              = aws_vpc.malgus_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.malgus_territory01.region}.ssmmessages"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = aws_subnet.malgus_private_subnets[*].id
  security_group_ids = [aws_security_group.malgus_vpce_sg.id]

  tags = {
    Name = "${local.malgus_prefix}-vpce-ssmmessages01"
  }
}

############################################
# VPC Endpoint - CloudWatch Logs (Interface)
############################################

# Explanation: CloudWatch Logs is the ship’s black box—Chewbacca wants crash data, always.
resource "aws_vpc_endpoint" "vpce_logs01" {
  vpc_id              = aws_vpc.malgus_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.malgus_territory01.region}.logs"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = aws_subnet.malgus_private_subnets[*].id
  security_group_ids = [aws_security_group.malgus_vpce_sg.id]

  tags = {
    Name = "${local.malgus_prefix}-vpce-logs01"
  }
}

############################################
# VPC Endpoint - Secrets Manager (Interface)
############################################

# Explanation: Secrets Manager is the locked vault—Chewbacca doesn’t put passwords on sticky notes.
resource "aws_vpc_endpoint" "vpce_secrets01" {
  vpc_id              = aws_vpc.malgus_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.malgus_territory01.region}.secretsmanager"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = aws_subnet.malgus_private_subnets[*].id
  security_group_ids = [aws_security_group.malgus_vpce_sg.id]

  tags = {
    Name = "${local.malgus_prefix}-vpce-secrets01"
  }
}

############################################
# Optional: VPC Endpoint - KMS (Interface)
############################################

# Explanation: KMS is the encryption kyber crystal—Chewbacca prefers locked doors AND locked safes.
resource "aws_vpc_endpoint" "vpce_kms01" {
  vpc_id              = aws_vpc.malgus_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.malgus_territory01.region}.kms"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = aws_subnet.malgus_private_subnets[*].id
  security_group_ids = [aws_security_group.malgus_vpce_sg.id]

  tags = {
    Name = "${local.malgus_prefix}-vpce-kms01"
  }
}


############################################
# Least-Privilege IAM (BONUS A)
############################################

# Explanation: Chewbacca doesn’t hand out the Falcon keys—this policy scopes reads to your lab paths only.
resource "aws_iam_policy" "malgus_leastpriv_read_params01" {
  name        = "${local.malgus_prefix}-lp-ssm-read01"
  description = "Least-privilege read for SSM Parameter Store under /lab/db/*"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadLabDbParams"
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParametersByPath"
        ]
        Resource = [
          "arn:aws:ssm:${data.aws_region.malgus_territory01.region}:${data.aws_caller_identity.malgus_clan01.account_id}:parameter/lab/db/*"
        ]
      }
    ]
  })
}

# Explanation: Chewbacca only opens *this* vault—GetSecretValue for only your secret (not the whole planet).
resource "aws_iam_policy" "malgus_leastpriv_read_secret01" {
  name        = "${local.malgus_prefix}-lp-secrets-read01"
  description = "Least-privilege read for the lab DB secret"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadOnlyLabSecret"
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = local.malgus_secret_arn_guess
      }
    ]
  })
}

# Explanation: When the Falcon logs scream, this lets Chewbacca ship logs to CloudWatch without giving away the Death Star plans.
resource "aws_iam_policy" "malgus_leastpriv_cwlogs01" {
  name        = "${local.malgus_prefix}-lp-cwlogs01"
  description = "Least-privilege CloudWatch Logs write for the app log group"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "WriteLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = [
          "${aws_cloudwatch_log_group.malgus_log_group08.arn}:*"
        ]
      }
    ]
  })
}

# Explanation: Attach the scoped policies—Chewbacca loves power, but only the safe kind.
resource "aws_iam_role_policy_attachment" "malgus_attach_lp_params01" {
  role       = aws_iam_role.malgus_ec2_role01.name
  policy_arn = aws_iam_policy.malgus_leastpriv_read_params01.arn
}

resource "aws_iam_role_policy_attachment" "malgus_attach_lp_secret01" {
  role       = aws_iam_role.malgus_ec2_role01.name
  policy_arn = aws_iam_policy.malgus_leastpriv_read_secret01.arn
}

resource "aws_iam_role_policy_attachment" "malgus_attach_lp_cwlogs01" {
  role       = aws_iam_role.malgus_ec2_role01.name
  policy_arn = aws_iam_policy.malgus_leastpriv_cwlogs01.arn
}
