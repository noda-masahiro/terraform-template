resource "aws_ecr_repository" "main" {
  for_each = { for repo in var.repositories : repo.name => repo }

  name                 = "${var.name_prefix}-${each.value.name}"
  image_tag_mutability = try(each.value.image_tag_mutability, "MUTABLE")

  image_scanning_configuration {
    scan_on_push = try(each.value.scan_on_push, true)
  }

  encryption_configuration {
    encryption_type = try(each.value.encryption_type, "AES256")
  }

  tags = merge(var.common_tags, var.tags, try(each.value.tags, {}), {
    Name = "${var.name_prefix}-${each.value.name}"
  })
}

resource "aws_ecr_repository_policy" "main" {
  for_each = { for repo in var.repositories : repo.name => repo if try(repo.policy, null) != null }

  repository = aws_ecr_repository.main[each.key].name
  policy     = each.value.policy
}
