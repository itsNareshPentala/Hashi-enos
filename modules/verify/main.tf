# modules/verify/main.tf

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Data source to get the EC2 instance details
data "aws_instance" "test" {
  instance_id = var.instance_id
}

# Local values for verification
locals {
  instance_exists    = data.aws_instance.test.id != ""
  instance_running   = data.aws_instance.test.instance_state == "running"
  verification_passed = local.instance_exists && local.instance_running
}

# Verification resource using null_resource to run checks
resource "null_resource" "verify_instance" {
  # This resource will always run
  triggers = {
    always_run = timestamp()
  }

  # Use local-exec to run verification commands
  provisioner "local-exec" {
    command = <<-EOT
      echo "=== EC2 Instance Verification ==="
      echo "Instance ID: ${data.aws_instance.test.id}"
      echo "Instance State: ${data.aws_instance.test.instance_state}"
      echo "Instance Type: ${data.aws_instance.test.instance_type}"
      echo "Public IP: ${data.aws_instance.test.public_ip}"
      echo "Private IP: ${data.aws_instance.test.private_ip}"
      echo "AZ: ${data.aws_instance.test.availability_zone}"
      echo "Security Groups: ${join(",", data.aws_instance.test.vpc_security_group_ids)}"
      
      if [ "${local.verification_passed}" = "true" ]; then
        echo "✅ VERIFICATION PASSED: Instance exists and is running"
        exit 0
      else
        echo "❌ VERIFICATION FAILED: Instance check failed"
        echo "Instance exists: ${local.instance_exists}"
        echo "Instance running: ${local.instance_running}"
        exit 1
      fi
    EOT
  }
}

# AWS CLI-based verification (alternative method)
resource "null_resource" "aws_cli_verify" {
  depends_on = [null_resource.verify_instance]

  triggers = {
    instance_id = var.instance_id
  }

  provisioner "local-exec" {
    command = <<-EOT
      echo "=== AWS CLI Verification ==="
      
      # Check if AWS CLI is available
      if ! command -v aws &> /dev/null; then
        echo "⚠️  AWS CLI not found, skipping CLI verification"
        exit 0
      fi
      
      # Verify instance using AWS CLI
      INSTANCE_STATE=$(aws ec2 describe-instances \
        --region ${var.aws_region} \
        --instance-ids ${var.instance_id} \
        --query 'Reservations[0].Instances[0].State.Name' \
        --output text 2>/dev/null || echo "ERROR")
      
      if [ "$INSTANCE_STATE" = "running" ]; then
        echo "✅ AWS CLI Verification: Instance is running"
      elif [ "$INSTANCE_STATE" = "ERROR" ]; then
        echo "❌ AWS CLI Verification: Failed to query instance"
      else
        echo "⚠️  AWS CLI Verification: Instance state is $INSTANCE_STATE"
      fi
    EOT
  }
}