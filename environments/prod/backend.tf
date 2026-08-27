# The actual S3 backend block lives in providers.tf as `backend "s3" {}`
# (Terraform requires the block to be empty when using partial configuration).
#
# Initialize with:
#
#   terraform init -backend-config=backend.conf
#
# where backend.conf looks like (values come from the bootstrap module's
# `backend_config_snippet` output):
#
#   bucket         = "faraday-dc2-tfstate"
#   key            = "faraday-dc2/prod/terraform.tfstate"
#   region         = "ap-south-1"
#   dynamodb_table = "faraday-dc2-tf-locks"
#   encrypt        = true
#
# See backend.conf.example in this directory.
