#Requires -Version 7.0
# Start an SSM Session Manager connection to the EC2 instance
$ErrorActionPreference = 'Stop'

$INSTANCE_ID = aws ec2 describe-instances --filters "Name=tag:Name,Values=aws-project1-ubuntu" --query "Reservations[].Instances[].InstanceId" --output text

if (-not $INSTANCE_ID) {
    Write-Host "ERROR: No instance found with tag Name=aws-project1-ubuntu" -ForegroundColor Red
    exit 1
}

Write-Host "Connecting to instance: $INSTANCE_ID" -ForegroundColor Green
aws ssm start-session --target $INSTANCE_ID
