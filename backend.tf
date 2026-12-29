# -----------------------------------------------------------------------------
# S3 + DynamoDB Remote Backend
# -----------------------------------------------------------------------------
# Uncomment and fill in your bucket details to enable remote state storage.
# Terraform will create the DynamoDB table automatically if it doesn't exist
# (requires DynamoDB CreateTable permissions).
#
# IMPORTANT: The S3 bucket must already exist. Terraform cannot create S3 buckets
# via a backend configuration. Create the bucket manually in the AWS console
# or via AWS CLI before enabling this backend.
#
# Example CLI to create the DynamoDB lock table:
#   aws dynamodb create-table \
#     --table-name terraform-aws-locks \
#     --attribute-name LockID \
#     --attribute-type S \
#     --key-type HASH \
#     --billing-mode PAY_PER_REQUEST
# -----------------------------------------------------------------------------

# terraform {
#   backend "s3" {
#     # REPLACE with your S3 bucket name
#     # bucket = "your-terraform-state-bucket"

#     # REPLACE with the key prefix inside the bucket (e.g. "terraform.tfstate")
#     # key = "terraform.tfstate"

#     # REPLACE with your AWS region
#     # region = "us-east-1"

#     # Enable state locking via DynamoDB
#     # dynamodb_table = "terraform-aws-locks"

#     # Recommended: encrypt state at rest
#     # encrypt = true
#   }
# }
