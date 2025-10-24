# terraform/ec2/outputs.tf

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.test.id
}

output "instance_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.test.public_ip
}

output "instance_private_ip" {
  description = "Private IP address of the EC2 instance"
  value       = aws_instance.test.private_ip
}

output "instance_state" {
  description = "State of the EC2 instance"
  value       = aws_instance.test.instance_state
}

output "security_group_id" {
  description = "ID of the security group"
  value       = aws_security_group.enos_test.id
}

output "ami_id" {
  description = "AMI ID used for the instance"
  value       = aws_instance.test.ami
}