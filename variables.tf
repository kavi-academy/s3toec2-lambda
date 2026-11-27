variable "aws_region" {
  description = "aws region"
  default    = "us-east-1"
}

variable "aws_profile" {
  description = "aws profile"
  default     = "tf-admin"
}

variable "environment" {
  description = "environment name"
  default     = "dev"
}

variable "s3_bucket_name" {
  type    = string
  default = "s3toec2lambda-fortestingat2026112708363452"
}

data "aws_s3_bucket" "artifact_bucket" {
  bucket = var.s3_bucket_name
}

locals {
  s3_bucket_name = data.aws_s3_bucket.artifact_bucket.bucket
}
variable "ec2_instance_type" {
  description = "EC2 instance type"
  default     = "t2.micro"
}

variable "ec2_destination_path" {
  description = "Destination path on EC2 instance"
  default     = "/home/ec2-user/uploads"
}

variable "lambda_function_name" {
  description = "Lambda function name"
  default     = "s3-to-ec2-trigger"
}