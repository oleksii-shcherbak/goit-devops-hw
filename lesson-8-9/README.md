# Lesson 8–9 · Jenkins and Argo CD

Jenkins builds Container Notes with a Kubernetes Kaniko agent, pushes to ECR,
and commits the image tag to [GitOps main](https://github.com/oleksii-shcherbak/goit-devops-gitops/tree/main).
Argo CD auto-syncs the chart to EKS. The EBS CSI driver provides storage for Jenkins.

## Provision

Run from `lesson-8-9/` with Terraform, AWS CLI v2, kubectl, GitHub CLI, and an
authenticated AWS profile. The lab runs in `us-west-2`.

```sh
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply
export TF_VAR_state_bucket_name="$(terraform -chdir=bootstrap output -raw state_bucket_name)"
terraform -chdir=foundation init -backend-config="bucket=$TF_VAR_state_bucket_name"
terraform -chdir=foundation apply
export TF_VAR_operator_cidr="$(curl -4fsS https://checkip.amazonaws.com)/32"
terraform init -backend-config="bucket=$TF_VAR_state_bucket_name"
terraform apply

export AWS_REGION=us-west-2 KUBECONFIG="$PWD/.kubeconfig"
aws eks update-kubeconfig --name "$(terraform output -raw cluster_name)"
export TF_VAR_kubeconfig_path="$KUBECONFIG"
terraform -chdir=platform init -backend-config="bucket=$TF_VAR_state_bucket_name"
terraform -chdir=platform apply
```

Add a write-enabled SSH deploy key to the GitOps repository. Install its private
key and GitHub's verified host key as a Kubernetes Secret. Keep the private
key out of Git and Terraform state.

```sh
key_dir="$(mktemp -d)"
ssh-keygen -q -t ed25519 -N '' -f "$key_dir/id_ed25519"
gh repo deploy-key add "$key_dir/id_ed25519.pub" --repo oleksii-shcherbak/goit-devops-gitops --title 'Jenkins GitOps' --allow-write
gh api meta --jq '.ssh_keys[] | select(startswith("ssh-ed25519 "))' |
  sed 's/^/github.com /' > "$key_dir/known_hosts"
kubectl -n jenkins create secret generic gitops-deploy-key \
  --from-file="$key_dir/id_ed25519" --from-file="$key_dir/known_hosts"
kubectl -n django create secret generic django-secrets \
  --from-literal="DJANGO_SECRET_KEY=$(openssl rand -hex 32)" \
  --from-literal="POSTGRES_PASSWORD=$(openssl rand -hex 16)"
```

## Verify

```sh
kubectl -n jenkins port-forward svc/jenkins 8080:8080
```

Open [Jenkins](http://localhost:8080), sign in using the `jenkins` Secret in
namespace `jenkins` (keys `jenkins-admin-user` and `jenkins-admin-password`).
Run `django-ci` once to register SCM polling. Check
that a subsequent source commit produces an ECR tag and updates GitOps `main`.

```sh
kubectl -n argocd get application django
kubectl -n django get deployment django -o jsonpath='{.spec.template.spec.containers[0].image}'
kubectl -n django port-forward svc/django 8000:80
```

Expect Argo CD to report `Synced` and `Healthy`, with the same tag running in
Django. To use the Argo CD UI, port-forward `svc/argocd-server 8443:443` in
namespace `argocd` and sign in using `argocd-initial-admin-secret`.

## Clean up

Revoke the GitOps deploy key. Destroy the platform before EKS, and remove the
CI image tags from ECR before destroying the foundation. The backend cleanup
deletes state history. Run it only for a dedicated lab after the other stacks
have been removed.

```sh
terraform -chdir=platform destroy
terraform destroy
terraform -chdir=foundation destroy
terraform -chdir=bootstrap apply -var='allow_state_bucket_deletion=true'
terraform -chdir=bootstrap destroy -var='allow_state_bucket_deletion=true'
```
