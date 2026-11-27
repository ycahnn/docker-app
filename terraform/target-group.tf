
# 1. Target Group 생성
resource "aws_lb_target_group" "web" {
  name        = "skkuding-terraform-tg"
  port        = 3000
  protocol    = "HTTP"
  vpc_id      = "vpc-09482bde2352b056f"
  target_type = "instance"

  health_check {
    enabled             = true
    path                = "/health"
    protocol            = "HTTP"
    port                = "traffic-port"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

# 2. 기존 EC2를 Target Group에 등록
resource "aws_lb_target_group_attachment" "web_ec2" {
  target_group_arn = aws_lb_target_group.web.arn
  target_id        = "i-006925947f0bc54d7"
  port             = 3000
}
