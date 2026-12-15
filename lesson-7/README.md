# Lesson 7 · Django on EKS with Helm

EKS uses the Lesson 5 VPC in `us-west-2`. Helm deploys Container Notes from
ECR with a public LoadBalancer, a ConfigMap, and CPU autoscaling from 2 to 6
pods at 70%. PostgreSQL uses temporary storage for this lab.

## Provision

Run from `lesson-7/` with Terraform, an AWS CLI profile, Docker with Buildx,
kubectl, Helm, and OpenSSL. Set `AWS_PROFILE` to your profile.

For a fresh lab, create the state backend and Lesson 5 foundation.

```sh
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply
export TF_VAR_state_bucket_name="$(terraform -chdir=bootstrap output -raw state_bucket_name)"
terraform -chdir=foundation init -backend-config="bucket=$TF_VAR_state_bucket_name"
terraform -chdir=foundation apply
```

For an existing Lesson 5 deployment, set `TF_VAR_state_bucket_name` to its
state bucket, then run the foundation commands to add the subnet tags.

```sh
export TF_VAR_operator_cidr="$(curl -4fsS https://checkip.amazonaws.com)/32"
terraform init -backend-config="bucket=$TF_VAR_state_bucket_name"
terraform apply
export AWS_REGION=us-west-2 KUBECONFIG="$PWD/.kubeconfig"
aws eks update-kubeconfig --name "$(terraform output -raw cluster_name)"
```

## Publish and deploy

```sh
repo="$(terraform output -raw ecr_repository_url)"
aws ecr get-login-password | docker login --username AWS --password-stdin "${repo%%/*}"
docker buildx build --platform linux/arm64 --push -t "$repo:lesson-7" app

kubectl create namespace lesson-7
kubectl -n lesson-7 create secret generic django-secrets \
  --from-literal="DJANGO_SECRET_KEY=$(openssl rand -hex 32)" \
  --from-literal="POSTGRES_PASSWORD=$(openssl rand -hex 16)"

helm upgrade --install django charts/django-app -n lesson-7 \
  -f charts/django-app/values-eks.yaml --set-string image.repository="$repo" \
  --wait --wait-for-jobs --timeout 10m

host="$(kubectl -n lesson-7 get svc django -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')"
helm upgrade django charts/django-app -n lesson-7 --reuse-values \
  --set-string "config.DJANGO_ALLOWED_HOSTS=localhost\,127.0.0.1\,$host" --wait --wait-for-jobs
curl -fS --connect-timeout 5 --retry 90 --retry-all-errors --retry-delay 4 "http://$host/"
kubectl -n lesson-7 get pods,svc,hpa
```

## Clean up

Remove the Helm release before destroying EKS so Kubernetes can remove the
load balancer. For a fresh lab, delete the image and the foundation afterward.
Delete the backend only if it serves this lab alone and its history may be
discarded.

```sh
helm uninstall django -n lesson-7 --wait --timeout 10m
terraform destroy
aws ecr batch-delete-image --repository-name "${repo##*/}" --image-ids imageTag=lesson-7
terraform -chdir=foundation destroy
terraform -chdir=bootstrap apply -var='allow_state_bucket_deletion=true'
terraform -chdir=bootstrap destroy -var='allow_state_bucket_deletion=true'
```
