variable "project" { type = string }
variable "env" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "instance_type" { type = string }

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_security_group" "web" {
  name        = "${var.project}-${var.env}-web-sg"
  description = "HTTP uniquement, pas de SSH"
  vpc_id      = var.vpc_id
  tags        = { Name = "${var.project}-${var.env}-web-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  #checkov:skip=CKV_AWS_260:HTTP public impose par l architecture
  security_group_id = aws_security_group.web.id
  description       = "HTTP public"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  #checkov:skip=CKV_AWS_382:Sortie libre imposee par l architecture
  security_group_id = aws_security_group.web.id
  description       = "Sortie libre (impose par le schema)"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_instance" "web" {
  #checkov:skip=CKV_AWS_88:IP publique imposee par l architecture
  #checkov:skip=CKV_AWS_126:Monitoring detaille payant, inutile pour un TP
  #checkov:skip=CKV_AWS_135:t3 est optimise EBS par defaut
  #checkov:skip=CKV2_AWS_41:Aucun acces aux API AWS, donc pas de role IAM
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/templates/user_data.sh.tpl", {
    project = var.project
    env     = var.env
  })
  user_data_replace_on_change = true
  depends_on                  = [aws_vpc_security_group_egress_rule.all, aws_vpc_security_group_ingress_rule.http]

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags = { Name = "${var.project}-${var.env}-web" }
}

output "public_dns" { value = aws_instance.web.public_dns }
output "instance_id" { value = aws_instance.web.id }
