resource "aws_instance" "main" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = var.security_group_ids
  subnet_id              = var.subnet_id
  iam_instance_profile   = var.iam_instance_profile_name

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = var.root_volume_type
    delete_on_termination = var.root_delete_on_termination
    encrypted             = var.root_encrypted
  }

  tags = merge(var.common_tags, var.tags, {
    Name = "${var.name_prefix}-${var.instance_name}"
  })
}

resource "aws_iam_instance_profile" "main" {
  name = var.iam_instance_profile_name
  role = var.iam_instance_profile_role_name
}
