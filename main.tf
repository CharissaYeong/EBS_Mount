locals {
  name = "charissa"
}

resource "aws_security_group" "allow_ssh" {
  name        = "allow_ssh_vpc"
  vpc_id      = data.aws_vpc.selected.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "ec2" {
  ami           = data.aws_ami.amazon_linux_2023.id
  instance_type = "t3.micro"

  #user_data = file("${path.module}/init.sh")

  key_name      = aws_key_pair.key_pair.key_name
  
  subnet_id              = data.aws_subnets.public_list.ids[0]
  vpc_security_group_ids = [aws_security_group.allow_ssh.id]

  associate_public_ip_address = true 

  tags = {
    Name = "${local.name}-ec2"
  }
}


resource "aws_ebs_volume" "ebs" {
  availability_zone = aws_instance.ec2.availability_zone
  
  type       = "gp3"
  size       = 1
  iops       = 3000
  throughput = 125

  tags = {
    Name = "${local.name}-ebs-volume"
  }
}


resource "aws_volume_attachment" "ebs_attach" {
  device_name = "/dev/sdh"
  volume_id   = aws_ebs_volume.ebs.id
  instance_id = aws_instance.ec2.id
}