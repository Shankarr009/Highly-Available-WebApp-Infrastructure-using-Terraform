resource "aws_security_group" "alb_sg" {
  name        = "alb_sg"
  description = "allow inbound traffic"
  vpc_id      = aws_vpc.my_vpc.id

  tags = {
    Name = "ALB_SG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_http_in" {
  security_group_id = aws_security_group.alb_sg.id

  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80

  cidr_ipv4 = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "outbound" {
  security_group_id = aws_security_group.alb_sg.id

  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80

  referenced_security_group_id = aws_security_group.ec2_sg.id
}





resource "aws_security_group" "ec2_sg" {
  name   = "ec2_sg"
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name = "EC2_SG"
  }

}

resource "aws_vpc_security_group_ingress_rule" "ec2_http_in" {
  security_group_id = aws_security_group.ec2_sg.id

  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80

  referenced_security_group_id = aws_security_group.alb_sg.id


}

resource "aws_vpc_security_group_egress_rule" "ec2_out" {
  security_group_id = aws_security_group.ec2_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"

}