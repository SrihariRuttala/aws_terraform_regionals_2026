# AD Domain Controller Instances
resource "aws_instance" "dc" {
  count                  = var.num_competitors
  ami                    = var.dc_ami
  instance_type          = var.dc_instance_type
  subnet_id              = var.subnet_ids[count.index]
  key_name               = var.key_pair_name
  vpc_security_group_ids = [var.windows_sg_id, var.intra_subnet_sg_ids[count.index]]


  tags = {
    Name = "competitor-${format("%02d", count.index + 1)}-dc"
  }
}

# Windows Client Instances
resource "aws_instance" "win_client" {
  count                  = var.num_competitors
  ami                    = var.win_client_ami
  instance_type          = var.win_client_instance_type
  subnet_id              = var.subnet_ids[count.index]
  key_name               = var.key_pair_name
  vpc_security_group_ids = [var.windows_sg_id, var.intra_subnet_sg_ids[count.index]]

  tags = {
    Name = "competitor-${format("%02d", count.index + 1)}-winclient"
  }
}

# Ubuntu Client Instances
resource "aws_instance" "linux_client" {
  count                  = var.num_competitors
  ami                    = var.linux_client_ami
  instance_type          = var.linux_client_instance_type
  subnet_id              = var.subnet_ids[count.index]
  key_name               = var.key_pair_name
  vpc_security_group_ids = [var.ubuntu_sg_id, var.intra_subnet_sg_ids[count.index]]

  tags = {
    Name = "competitor-${format("%02d", count.index + 1)}-linclient"
  }
}
