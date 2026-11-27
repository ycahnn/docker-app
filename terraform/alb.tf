
# 1. Application Load Balancer 생성
resource "aws_lb" "main" {
  name               = "skkuding-terraform-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [
    aws_security_group.alb.id
  ]

  subnets = [
    "subnet-0ba0542c0ccd8d6d6",
    "subnet-0ad16e12a709628e2"
  ]

  tags = {
    Name = "skkuding-terraform-alb"
  }
}

# 2. HTTP Listener 생성
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

# 3. 생성된 ALB 주소 출력
output "alb_dns_name" {
  value = aws_lb.main.dns_name
}
