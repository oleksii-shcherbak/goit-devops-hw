# Lesson 5 · Terraform on AWS

This project creates a Terraform state backend, a VPC with six subnets across
three Availability Zones, and an ECR repository in `us-west-2`.

| Path | Purpose |
| --- | --- |
| `bootstrap/main.tf` | Creates the state backend using its own local state. |
| `backend.tf` | Configures the workload state in S3 with DynamoDB locking. |
| `main.tf` and `outputs.tf` | Deploy the VPC and ECR modules and expose their IDs and URL. |
| `modules/s3-backend` | Creates a versioned, encrypted S3 bucket with public access blocked and a DynamoDB table with a string `LockID` key. |
| `modules/vpc` | Creates three public and three private subnets. Public traffic uses an Internet Gateway. Private outbound traffic uses one NAT Gateway in the first public subnet. |
| `modules/ecr` | Creates an encrypted ECR repository with immutable tags, scan on push, and a policy limited to image push and pull. |

The bootstrap stack must run first so the bucket and lock table exist before
Terraform initializes the workload backend. Keep the bootstrap state file in a
secure location until cleanup. DynamoDB locking is deprecated in Terraform and
is used here as required by the assignment. See the [S3 backend documentation](https://developer.hashicorp.com/terraform/language/backend/s3).

## Prerequisites

- Terraform 1.14.9 or later and AWS CLI v2.
- An authenticated AWS profile with permissions for S3, DynamoDB, VPC, and ECR.
- Run the commands below from `lesson-5/`. Set `AWS_PROFILE` to your profile
  name if you use a named profile. Confirm the AWS account before applying.

A NAT Gateway and its public IPv4 address incur charges while provisioned. The
single NAT Gateway serves all private subnets for this lab. See [Amazon VPC pricing](https://aws.amazon.com/vpc/pricing/).

## Initialize and deploy

Verify your identity and create the backend resources.

```sh
aws sts get-caller-identity
terraform -chdir=bootstrap init
terraform -chdir=bootstrap plan -out=bootstrap.tfplan
terraform -chdir=bootstrap apply bootstrap.tfplan
terraform -chdir=bootstrap output
```

By default, the bucket is named `lesson-5-tfstate-<account-id>-us-west-2`.
To choose a different globally unique name, set `bucket_name` in
`bootstrap/terraform.tfvars` before applying.

Initialize the workload stack with that bucket and review the plan before
applying it.

```sh
state_bucket="$(terraform -chdir=bootstrap output -raw state_bucket_name)"
terraform init -backend-config="bucket=$state_bucket"
terraform plan -out=lesson-5.tfplan
terraform apply lesson-5.tfplan
terraform output
```

The ECR policy delegates push and pull to the current account by default. To
grant access to a specific IAM role or user, set `ecr_principal_arn` in
`terraform.tfvars` before planning. The identity still needs
`ecr:GetAuthorizationToken` in an IAM policy to authenticate to ECR. See the [ECR repository policy documentation](https://docs.aws.amazon.com/AmazonECR/latest/userguide/repository-policies.html).

## Verify

These AWS CLI commands check state versioning, the table key, the state object,
the deployed subnet and route topology, and the ECR scanning configuration.
Terraform holds the DynamoDB lock during operations that lock the state.

```sh
aws s3api get-bucket-versioning --bucket "$state_bucket" --region us-west-2
aws dynamodb describe-table --table-name terraform-locks --region us-west-2 \
  --query 'Table.KeySchema'
aws s3api head-object --bucket "$state_bucket" --key lesson-5/terraform.tfstate \
  --region us-west-2
vpc_id="$(terraform output -raw vpc_id)"
aws ec2 describe-subnets --filters "Name=vpc-id,Values=$vpc_id" --region us-west-2 \
  --query 'Subnets[].{Zone:AvailabilityZone,CIDR:CidrBlock,PublicIP:MapPublicIpOnLaunch}'
aws ec2 describe-route-tables --filters "Name=vpc-id,Values=$vpc_id" --region us-west-2 \
  --query 'RouteTables[].{Associations:Associations[].SubnetId,Routes:Routes}'
aws ecr describe-repositories --repository-names lesson-5-ecr --region us-west-2 \
  --query 'repositories[0].{URL:repositoryUri,ScanOnPush:imageScanningConfiguration.scanOnPush}'
```

To check the Terraform configuration locally with the mocked AWS provider, use
a fresh checkout. These commands do not provision resources.

```sh
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform test
terraform -chdir=bootstrap init -backend=false
terraform -chdir=bootstrap validate
terraform -chdir=bootstrap test
```

## Destroy

Remove the workload stack first while its state bucket and lock table still
exist. If you pushed images to ECR, remove them before destroying the workload.
Review the resources Terraform proposes to delete.

```sh
terraform destroy
```

Once that succeeds, confirm the bucket belongs to this lab and its state
history can be discarded. The following commands first enable deletion of
versioned objects and then remove the bucket and lock table.

```sh
terraform -chdir=bootstrap apply -var='allow_state_bucket_deletion=true'
terraform -chdir=bootstrap destroy -var='allow_state_bucket_deletion=true'
```
