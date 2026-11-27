# ec2 Create

data "aws_ami" "amazon_linux_image" {
  most_recent      = true
  owners           = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_iam_role" "ec2role" {
    name = "s3toec2-role"
    assume_role_policy = jsonencode ({
         Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid = "s3read"
        Principal = {
            Service =  "ec2.amazonaws.com"
        }
      }
    ]
    })
    tags = {
        Environment = var.environment
    }
}

resource "aws_iam_role_policy_attachment" "ssm_policy_instance" {
    role = aws_iam_role.ec2role.name
    policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "ec2_s3_read" {
    name = "ec2-s3-read"
    role = aws_iam_role.ec2role.name
    policy = jsonencode ({
        Version = "2012-10-17"
    Statement = [{
        Action = [
            "s3:GetObject",
            "s3:ListBucket"
        ]
        Effect = "Allow"
        Resource = [
        "arn:aws:s3:::${local.s3_bucket_name}",
        "arn:aws:s3:::${local.s3_bucket_name}/*"
      ]
        Sid = "S3BucketRead"
    }]
    })
}
resource "aws_iam_instance_profile" "ec2_profile" {
    name = "roletoec2inst"
    role = aws_iam_role.ec2role.name
}
resource "aws_security_group" "ec2_sg" {
    name = "ec2-sg"
    description = "Allow SSH and HTTP"

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
        description = "Allow all outbound"
    }
    tags = {
        name = "ec2tos3-sg"
        Environment = var.environment
    }
}

resource "aws_instance" "app1" {
    ami = data.aws_ami.amazon_linux_image.id
    instance_type = var.ec2_instance_type
    iam_instance_profile = aws_iam_instance_profile.ec2_profile.name
    vpc_security_group_ids = [aws_security_group.ec2_sg.id]
    
    user_data = <<-EOF
                mkdir -p ${var.ec2_destination_path}
    chown ec2-user:ec2-user ${var.ec2_destination_path}
    echo "s3toec2 receiver ready" >> /var/log/s3toec2.log
                EOF

    tags = {
        name = "copyfile"
        Environment = var.environment
    }
}
