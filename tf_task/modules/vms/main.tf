data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] 
}

data "aws_security_group" "web_sg" {
  filter {
    name   = "group-name"
    values = ["Web-server"] 
  }
}

data "aws_security_group" "mysql_sg" {
  filter {
    name   = "group-name"
    values = ["mysql-sg"] 
  }
}

locals {
    vms = { for vm in var.vms : vm.name => vm }
    sg_lookup = {
      "vm1" = data.aws_security_group.web_sg.id
      "vm2" = data.aws_security_group.mysql_sg.id
    }
}

resource "aws_key_pair" "public_key" {
  key_name   = "public-ssh-key-test"
  public_key = var.public_ssh
}

resource "aws_instance" "vmka" {
    for_each = local.vms

    associate_public_ip_address = each.value.public_ip
    instance_type = each.value.type
    ami = data.aws_ami.ubuntu.id
    key_name = aws_key_pair.public_key.key_name
    vpc_security_group_ids = [ local.sg_lookup[each.key] ]
    tags = {
      Name = each.value.name
    }
}