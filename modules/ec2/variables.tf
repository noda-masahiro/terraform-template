variable "env" {
  description = "Environment name (e.g. dev, stg, prd)"
  type        = string
}

variable "name_prefix" {
  description = "Name prefix for resources"
  type        = string
}

variable "instance_name" {
  description = "Instance name suffix"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "subnet_id" {
  description = "Subnet ID for the instance"
  type        = string
}

variable "security_group_ids" {
  description = "List of security group IDs for the instance"
  type        = list(string)
}

variable "iam_instance_profile_name" {
  description = "IAM instance profile name to attach to the instance"
  type        = string
}

variable "create_instance_profile" {
  description = "Whether to create an instance profile in this module"
  type        = bool
  default     = false
}

variable "iam_instance_profile_role_name" {
  description = "Role name for instance profile (if created by this module)"
  type        = string
  default     = null
}

variable "root_volume_size" {
  description = "Root EBS volume size (GiB)"
  type        = number
  default     = 20
}

variable "root_volume_type" {
  description = "Root EBS volume type"
  type        = string
  default     = "gp3"
}

variable "root_delete_on_termination" {
  description = "Whether to delete root volume on termination"
  type        = bool
  default     = true
}

variable "root_encrypted" {
  description = "Whether root volume is encrypted"
  type        = bool
  default     = true
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
