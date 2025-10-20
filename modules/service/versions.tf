/**
 * Service Module - Version Requirements
 * 
 * Terraform and provider version constraints for the service module.
 */

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.0, < 6.0"
    }
  }
}

