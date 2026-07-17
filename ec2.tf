resource "aws_instance" "web_1" {
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private-1.id
  

  user_data = <<-EOF
  #!/bin/bash
  yum install -y nginx
  echo "Server 1" > /usr/share/nginx/html/index.html
  systemctl enable nginx
  systemctl start nginx
  EOF

}



resource "aws_instance" "web2" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private-2.id
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  user_data = <<-EOF
  #!/bin/bash
  yum install -y nginx
  echo "Server 2" > /usr/share/nginx/html/index.html
  systemctl enable nginx
  systemctl start nginx
  EOF
}