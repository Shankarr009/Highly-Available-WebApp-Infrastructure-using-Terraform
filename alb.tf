resource "aws_lb" "my_alb" {
  name = "myalb"

  load_balancer_type = "application"
  internal           = false
  security_groups    = [aws_security_group.alb_sg.id]
  subnets = [aws_subnet.public-1.id,
             aws_subnet.public-2.id]

  tags = {
    Name = "main_alb"
  }

}

resource "aws_lb_target_group" "Target-1" {
  name     = "web-target-group"
  port     = 80
  protocol = "HTTP"

  vpc_id = aws_vpc.my_vpc.id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }


}

resource "aws_lb_target_group_attachment" "web1" {
  target_group_arn = aws_lb_target_group.Target-1.arn

  target_id = aws_instance.web_1.id
  port      = 80

}

resource "aws_lb_target_group_attachment" "web2" {
  target_group_arn = aws_lb_target_group.Target-1.arn

  target_id = aws_instance.web2.id
  port      = 80
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.my_alb.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.Target-1.arn
  }


}