variable "aws_region" {
  description = "AWS region to deploy into"
  default     = "us-east-1"
}

variable "key_pair_name" {
  description = "Name of your AWS EC2 Key Pair for SSH access"
  type        = string
}

variable "your_ip" {
  description = "Your laptop's public IP for Bastion SSH access"
  type        = string
}