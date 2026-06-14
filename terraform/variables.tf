variable "aws_region" {
  description = "AWS region for infrastructure"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name prefix for resources"
  type        = string
  default     = "fixwheel"
}

variable "instance_type" {
  description = "EC2 instance type for DevOps server"
  type        = string
  default     = "t3.medium"
}

variable "key_pair_name" {
  description = "Existing AWS key pair name for SSH access"
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "CIDR blocks allowed to SSH into the DevOps server"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
