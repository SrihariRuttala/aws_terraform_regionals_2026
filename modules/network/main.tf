# VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
}

# Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
}

# Subnets - one per competitor
resource "aws_subnet" "competitor" {
  count                   = var.num_competitors
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index + 1)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true
}

# Route Tables - one per subnet
resource "aws_route_table" "competitor" {
  count  = var.num_competitors
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
}

# Route Table Associations
resource "aws_route_table_association" "competitor" {
  count          = var.num_competitors
  subnet_id      = aws_subnet.competitor[count.index].id
  route_table_id = aws_route_table.competitor[count.index].id
}

# Data source for availability zones
data "aws_availability_zones" "available" {
  state = "available"
}
