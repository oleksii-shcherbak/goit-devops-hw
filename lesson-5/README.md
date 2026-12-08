# Lesson 5 · Terraform on AWS

- `modules/s3-backend` creates a versioned, encrypted S3 bucket and a DynamoDB
  lock table. Run `bootstrap/` first so the main stack can use this backend.
- `modules/vpc` creates three public and three private subnets, with an Internet
  Gateway for public traffic and a NAT Gateway for private outbound traffic.
- `modules/ecr` creates an ECR repository with scan on push and a push/pull policy.

Run from `lesson-5/` with Terraform 1.14.9+, AWS CLI v2, and an authenticated
AWS profile with permissions for these services. The stack uses `us-west-2`.

## Deploy and verify

```sh
aws sts get-caller-identity
terraform -chdir=bootstrap init
terraform -chdir=bootstrap plan
terraform -chdir=bootstrap apply

state_bucket="$(terraform -chdir=bootstrap output -raw state_bucket_name)"
terraform init -backend-config="bucket=$state_bucket"
terraform plan
terraform apply

terraform output
terraform plan
aws s3api head-object --bucket "$state_bucket" \
  --key lesson-5/terraform.tfstate --region us-west-2
```

Check for three subnet IDs in each list, an ECR URL, no pending changes, and
an S3 state object. Keep the bootstrap state file until cleanup.

## Clean up

The NAT Gateway and its public IPv4 address incur charges while provisioned.
Remove any images you pushed to ECR, then destroy the workload before deleting
the state bucket and lock table. The last two commands allow Terraform to
delete the bucket's version history.

```sh
terraform destroy
terraform -chdir=bootstrap apply -var='allow_state_bucket_deletion=true'
terraform -chdir=bootstrap destroy -var='allow_state_bucket_deletion=true'
```
