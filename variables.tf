variable "aws_region" {
  description = "AWS region for the S3 bucket"
  type        = string
  default     = "ap-southeast-1"
}

variable "project_name" {
  description = "Short project name, used in resource names and tags"
  type        = string
  default     = "static-site"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,30}$", var.project_name))
    error_message = "project_name must be 3-30 chars: lowercase letters, digits, hyphens."
  }
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "site_directory" {
  description = "Folder with the website files, relative to the project root"
  type        = string
  default     = "site"
}

variable "price_class" {
  description = "CloudFront price class (PriceClass_100 = cheapest edge locations)"
  type        = string
  default     = "PriceClass_100"

  validation {
    condition     = contains(["PriceClass_100", "PriceClass_200", "PriceClass_All"], var.price_class)
    error_message = "price_class must be PriceClass_100, PriceClass_200 or PriceClass_All."
  }
}

variable "force_destroy" {
  description = "Allow terraform destroy to delete the bucket even when it has objects"
  type        = bool
  default     = false
}