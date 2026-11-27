import boto3
import os
import json
import urllib.parse

def lambda_handler(event, context):
    """
    Triggered by S3 ObjectCreated events (filtered to .txt only via bucket notification).
    Uses SSM RunCommand to tell EC2 to pull the file from S3.
    """

    ec2_instance_id      = os.environ['EC2_INSTANCE_ID']
    ec2_destination_path = os.environ['EC2_DESTINATION_PATH']
    region               = os.environ['AWS_REGION']

    ssm = boto3.client('ssm', region_name=region)

    for record in event['Records']:
        bucket = record['s3']['bucket']['name']
        key    = urllib.parse.unquote_plus(record['s3']['object']['key'])

        # Safety check — only process .txt files
        if not key.endswith('.txt'):
            print(f"Skipping non-txt file: {key}")
            continue

        filename = key.split('/')[-1]  # get just the filename
        destination = f"{ec2_destination_path}/{filename}"

        print(f"New .txt file detected: s3://{bucket}/{key}")
        print(f"Sending SSM command to EC2 {ec2_instance_id} → {destination}")

        # SSM command: EC2 pulls the file from S3 using AWS CLI
        commands = [
            f"mkdir -p {ec2_destination_path}",
            f"aws s3 cp s3://{bucket}/{key} {destination} --region {region}",
            f"echo 'File copied: {filename} at $(date)' >> /var/log/s3toec2.log"
        ]

        response = ssm.send_command(
            InstanceIds=[ec2_instance_id],
            DocumentName="AWS-RunShellScript",
            Parameters={"commands": commands},
            Comment=f"Copy {filename} from S3 to EC2"
        )

        command_id = response['Command']['CommandId']
        print(f"SSM Command sent. CommandId: {command_id}")

    return {
        "statusCode": 200,
        "body": json.dumps("Files dispatched to EC2 via SSM")
    }
