#!/bin/bash
# Start an SSM Session Manager connection to the EC2 instance
set -euo pipefail

INSTANCE_ID=$(aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=aws-project1-ubuntu" \
  --query "Reservations[].Instances[].InstanceId" \
  --output text)

if [ -z "$INSTANCE_ID" ]; then
  echo "ERROR: No instance found with tag Name=aws-project1-ubuntu"
  exit 1
fi

echo "Connecting to instance: $INSTANCE_ID"
aws ssm start-session --target "$INSTANCE_ID"
