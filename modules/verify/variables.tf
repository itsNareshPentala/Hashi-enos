# modules/verify/variables.tf

variable "instance_id" {
  description = "ID of the EC2 instance to verify"
  type        = string
}

variable "aws_region" {
  description = "AWS region where the instance is located"
  type        = string
  default     = "us-east-1"
}