resource "aws_iam_role" "lambda_role" {
  name = "s3toec2-lambda-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = { Environment = var.environment }
  
}
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "lambda_ssm_ec2" {
  name = "lambda-ssm-ec2-policy"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:SendCommand",
          "ssm:GetCommandInvocation"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances"
        ]
        Resource = "*"
      }
    ]
  })
}

data "archive_file" "lambda_zip" {
  type = "zip"
  source_file = "${path.module}/lambda/s3_to_ec2.py"
  output_path = "${path.module}/lambda/s3_to_ec2.zip"
}
resource "aws_lambda_function" "s3_to_ec2" {
  function_name    = var.lambda_function_name
  role             = aws_iam_role.lambda_role.arn
  handler          = "s3_to_ec2.lambda_handler"
  runtime          = "python3.9"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      S3_BUCKET_NAME     = local.s3_bucket_name
      EC2_INSTANCE_ID    = aws_instance.app1.id
      EC2_DESTINATION_PATH = var.ec2_destination_path
    }
  }

  tags = { Environment = var.environment }
  depends_on = [aws_iam_role_policy_attachment.lambda_basic]
}
resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowExecutionFromS3"
  action = "lambda:InvokeFunction"
  function_name = aws_lambda_function.s3_to_ec2.function_name
  principal = "s3.amazonaws.com"
  # lambda1.tf
source_arn = data.aws_s3_bucket.artifact_bucket.arn

}
