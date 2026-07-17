output "vpc_id" {
  value = aws_vpc.my_vpc.id
}

output "alb_dns_name" {
  value = aws_lb.my_alb.dns_name
}

output "ec2_instance_ids" {
  value = [
    aws_instance.web1.id,
    aws_instance.web2.id
  ]
}
