# modules/verify/outputs.tf

output "verification_result" {
  description = "Result of the instance verification"
  value = {
    instance_id     = data.aws_instance.test.id
    instance_state  = data.aws_instance.test.instance_state
    instance_type   = data.aws_instance.test.instance_type
    public_ip       = data.aws_instance.test.public_ip
    private_ip      = data.aws_instance.test.private_ip
    verified        = local.verification_passed
  }
}

output "instance_details" {
  description = "Detailed information about the verified instance"
  value = {
    ami_id              = data.aws_instance.test.ami
    availability_zone   = data.aws_instance.test.availability_zone
    instance_type       = data.aws_instance.test.instance_type
    key_name           = data.aws_instance.test.key_name
    security_groups    = data.aws_instance.test.vpc_security_group_ids
    subnet_id          = data.aws_instance.test.subnet_id
    tags               = data.aws_instance.test.tags
  }
}