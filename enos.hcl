# enos.hcl - Main Enos configuration file

terraform_cli "default" {
  plugin_cache_dir = var.terraform_plugin_cache_dir != null ? abspath(var.terraform_plugin_cache_dir) : null
}

provider "aws" "default" {
  region = var.aws_region
}

variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "eu-north-1"
}

variable "terraform_plugin_cache_dir" {
  description = "Terraform plugin cache directory"
  type        = string
  default     = null
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "enos-test-instance"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

scenario "ec2_basic" {
  description = "Create and verify EC2 instance"
  
  terraform_cli = terraform_cli.default
  
  providers = {
    aws = provider.aws.default
  }
  
  locals {
    instance_name = var.instance_name
    instance_type = var.instance_type
  }
  
  step "create_instance" {
    description = "Create EC2 instance using Terraform"
    
    module = module.create_ec2
    
    variables {
      instance_name = local.instance_name
      instance_type = local.instance_type
      aws_region    = var.aws_region
    }
  }
  
  step "verify_instance" {
    description = "Verify EC2 instance exists and is running"
    
    module = module.verify_ec2
    
    depends_on = [step.create_instance]
    
    variables {
      instance_id = step.create_instance.instance_id
      aws_region  = var.aws_region
    }
  }
}

module "create_ec2" {
  source = "./terraform/ec2"
}

module "verify_ec2" {
  source = "./modules/verify"
}