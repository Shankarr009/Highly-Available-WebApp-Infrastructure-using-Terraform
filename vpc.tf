# aws provider
provider "aws" {
  region = "ap-south-1"

}

#Main vpc infra
resource "aws_vpc" "my_vpc" {
  cidr_block           = var.cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "main-vpc"
  }
}

resource "aws_subnet" "public-1" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = "10.0.0.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet"
  }

}

resource "aws_subnet" "public-2" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-south-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet-2"
  }

}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Nmae = "main-igw"
  }

}
resource "aws_subnet" "private-1" {
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "ap-south-1a"

  tags = {
    Name = "private-subnet-1"
  }

}

resource "aws_subnet" "private-2" {
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "ap-south-1b"

  tags = {
    Name = "private-subnet-2"
  }

}

resource "aws_eip" "nat_eip" {
  domain = "vpc"
}

resource "aws_nat_gateway" "nat" {

  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public-1.id

  depends_on = [aws_internet_gateway.igw]

  tags = {
    Name = "main-NAT"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.my_vpc.id


  tags = {
    Name = "public-RT"
  }

}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name = "private-RT"
  }
}

resource "aws_route" "public-route" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id

}

resource "aws_route_table_association" "public-1" {
  route_table_id = aws_route_table.public.id
  subnet_id      = aws_subnet.public-1.id

}

resource "aws_route_table_association" "public-2" {
  route_table_id = aws_route_table.public.id
  subnet_id      = aws_subnet.public-2.id

}

resource "aws_route" "private-route" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat.id

}
resource "aws_route_table_association" "private-1" {
  route_table_id = aws_route_table.private.id
  subnet_id      = aws_subnet.private-1.id

}

resource "aws_route_table_association" "private-2" {
  route_table_id = aws_route_table.private.id
  subnet_id      = aws_subnet.private-2.id

}
