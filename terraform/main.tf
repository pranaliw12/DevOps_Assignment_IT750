locals {
  name_prefix = "devops-assgn-it750"
}

resource "tls_private_key" "generated" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_file" "private_key_pem" {
  content  = tls_private_key.generated.private_key_pem
  filename = "${path.module}/terraform-key.pem"
  file_permission = "0600"
}

resource "aws_key_pair" "generated" {
  key_name   = "${local.name_prefix}-key"
  public_key = tls_private_key.generated.public_key_openssh
}

resource "aws_security_group" "sg" {
  name        = "${local.name_prefix}-sg"
  description = "Allow SSH, HTTP, Docker Swarm ports"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 2377
    to_port     = 2377
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 7946
    to_port     = 7946
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 7946
    to_port     = 7946
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 4789
    to_port     = 4789
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
}

resource "aws_instance" "controller" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.generated.key_name
  security_groups        = [aws_security_group.sg.name]
  tags = { Name = "${local.name_prefix}-controller" }
}

resource "aws_eip" "controller_eip" {
  instance = aws_instance.controller.id
}

resource "aws_instance" "manager" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.generated.key_name
  security_groups        = [aws_security_group.sg.name]
  tags = { Name = "${local.name_prefix}-manager" }
}

resource "aws_eip" "manager_eip" {
  instance = aws_instance.manager.id
}

resource "aws_instance" "worker_a" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.generated.key_name
  security_groups        = [aws_security_group.sg.name]
  tags = { Name = "${local.name_prefix}-worker-a" }
}

resource "aws_eip" "worker_a_eip" {
  instance = aws_instance.worker_a.id
}

resource "aws_instance" "worker_b" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.generated.key_name
  security_groups        = [aws_security_group.sg.name]
  tags = { Name = "${local.name_prefix}-worker-b" }
}

resource "aws_eip" "worker_b_eip" {
  instance = aws_instance.worker_b.id
}
