data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

data "aws_vpc" "selected" {
  id = "vpc-0a498991ea4dd5943"
}

data "aws_subnets" "public_list" {
  filter {
    name   = "tag:Name"
    values = ["*public*"] # "Contains" logic
  }

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
}
  