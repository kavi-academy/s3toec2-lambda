output "aws_instance_id" {
     value = aws_instance.app1.id
 }
 output "ec2_public_ip" {
  description = "EC2 public IP"
  value       = aws_instance.app1.public_ip
}

output "lambda_function_name" {
  description = "Lambda function name"
  value       = aws_lambda_function.s3_to_ec2.function_name
}

output "lambda_function_arn" {
  description = "Lambda function ARN"
  value       = aws_lambda_function.s3_to_ec2.arn
}

output "s3_bucket_name" {
  value = data.aws_s3_bucket.artifact_bucket.bucket
}

output "upload_path_on_ec2" {
  description = "Directory on EC2 where .txt files are saved"
  value       = var.ec2_destination_path
}