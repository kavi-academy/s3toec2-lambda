resource "aws_s3_bucket_notification" "s3_notification" {
  bucket = data.aws_s3_bucket.artifact_bucket.id
  lambda_function {
    lambda_function_arn = aws_lambda_function.s3_to_ec2.arn
    events              = ["s3:ObjectCreated:*"]
    filter_suffix       = ".txt"
  }
}
