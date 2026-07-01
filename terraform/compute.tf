data "aws_ssm_parameter" "ubuntu_2404" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

resource "aws_key_pair" "main" {
  key_name   = "${local.project}-key"
  public_key = var.ssh_public_key
}

resource "aws_instance" "ubuntu" {
  ami                    = data.aws_ssm_parameter.ubuntu_2404.value
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.main.key_name
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.ubuntu.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name
  monitoring             = true

  root_block_device {
    volume_type = "gp3"
    volume_size = 30
    encrypted   = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "disabled"
  }

  user_data = replace(file("${path.module}/../cloud-init/user-data.yaml"), "\r\n", "\n")

  tags = { Name = "${local.project}-ubuntu" }

  depends_on = [aws_internet_gateway.main]
}

resource "aws_eip" "ubuntu" {
  instance = aws_instance.ubuntu.id
  domain   = "vpc"

  tags = { Name = "${local.project}-eip" }
}
