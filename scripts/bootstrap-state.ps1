#Requires -Version 7.0
# Bootstrap Terraform remote state (run once before first terraform init)
$ErrorActionPreference = 'Stop'

$BUCKET_NAME = "aws-project1-tfstate"
$TABLE_NAME = "tfstate-locks"
$REGION = "us-east-1"

Write-Host "Creating S3 bucket: $BUCKET_NAME" -ForegroundColor Green
aws s3api create-bucket --bucket $BUCKET_NAME --region $REGION --create-bucket-configuration LocationConstraint=$REGION

Write-Host "Enabling versioning" -ForegroundColor Green
aws s3api put-bucket-versioning --bucket $BUCKET_NAME --versioning-configuration Status=Enabled

Write-Host "Enabling server-side encryption" -ForegroundColor Green
aws s3api put-bucket-encryption --bucket $BUCKET_NAME --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

Write-Host "Blocking public access" -ForegroundColor Green
aws s3api put-public-access-block --bucket $BUCKET_NAME --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

Write-Host "Creating DynamoDB table: $TABLE_NAME" -ForegroundColor Green
aws dynamodb create-table --table-name $TABLE_NAME --attribute-definitions AttributeName=LockID,AttributeType=S --key-schema AttributeName=LockID,KeyType=HASH --billing-mode PAY_PER_REQUEST --region $REGION

Write-Host ""
Write-Host "Bootstrap complete." -ForegroundColor Cyan
Write-Host "Bucket: $BUCKET_NAME" -ForegroundColor Cyan
Write-Host "Table: $TABLE_NAME" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next: cd terraform && terraform init" -ForegroundColor Yellow
