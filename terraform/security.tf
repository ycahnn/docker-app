
# 1. ALB용 Security Group 생성
resource "aws_security_group" "alb" {
  name        = "skkuding-terraform-alb-sg"
  description = "Security group for Terraform ALB"
  vpc_id      = "vpc-09482bde2352b056f"
}

# 2. 인터넷 -> ALB : HTTP 80 허용
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

# 3. ALB -> EC2 : TCP 3000 허용
resource "aws_vpc_security_group_egress_rule" "alb_to_ec2" {
  security_group_id            = aws_security_group.alb.id
  ip_protocol                  = "tcp"
  from_port                    = 3000
  to_port                      = 3000
  referenced_security_group_id = "sg-0f1f5d4754e1b1fd9"
}

# 4. EC2 <- ALB : TCP 3000 허용
resource "aws_vpc_security_group_ingress_rule" "ec2_from_alb" {
  security_group_id            = "sg-0f1f5d4754e1b1fd9"
  ip_protocol                  = "tcp"
  from_port                    = 3000
  to_port                      = 3000
  referenced_security_group_id = aws_security_group.alb.id
}
