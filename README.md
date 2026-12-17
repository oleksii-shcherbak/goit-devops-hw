# Фінальний проєкт GoIT DevOps

Щербак Олексій Ігорович

Terraform створює VPC, EKS, ECR і приватну PostgreSQL у RDS в `us-west-2`. У Kubernetes працюють Jenkins, Argo CD, Django, Prometheus і Grafana. EKS API доступний з IP оператора, а RDS приймає з’єднання з групи безпеки вузлів EKS. Jenkins використовує IRSA для запису в ECR та окремий SSH-креденшел для запису в [GitOps-репозиторій](https://github.com/oleksii-shcherbak/goit-devops-final-gitops).

```mermaid
flowchart LR
    Commit["Коміт у final-project"] --> Jenkins["Jenkins · django-ci"]
    Jenkins -->|"Kaniko збирає образ із тегом коміту"| ECR["Amazon ECR"]
    Jenkins -->|"оновлює тег у Helm values"| GitOps["GitOps · main"]
    GitOps -->|"синхронізація Helm-чарта"| Argo["Argo CD"]
    Argo --> EKS["EKS · Django + HPA"]
    ECR -->|"завантажує образ"| EKS
    EKS -->|"PostgreSQL через TLS"| RDS["Amazon RDS"]
    Prom["Prometheus"] -->|"збирає /metrics"| EKS
    Grafana["Grafana"] -->|"запитує метрики"| Prom
```

## Розгортання

Потрібні Terraform 1.14.9+, AWS CLI з активним профілем, kubectl, Python 3, OpenSSH і GitHub CLI. Запускайте команди з кореня гілки `final-project`. `bootstrap/` створює S3 і DynamoDB, кореневий стек створює ресурси AWS, а `platform/` встановлює Helm-чарти після готовності EKS.

```bash
export AWS_PROFILE=goit-devops AWS_REGION=us-west-2
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply
STATE_BUCKET=$(terraform -chdir=bootstrap output -raw state_bucket_name)

terraform init -backend-config="bucket=$STATE_BUCKET"
export TF_VAR_operator_cidr="$(curl -4fsS https://checkip.amazonaws.com)/32"
terraform apply

export KUBECONFIG="$PWD/.kubeconfig"
aws eks update-kubeconfig --name "$(terraform output -raw cluster_name)" \
  --alias final-devops --kubeconfig "$KUBECONFIG"
export TF_VAR_kubeconfig_path="$KUBECONFIG" TF_VAR_state_bucket_name="$STATE_BUCKET"

terraform -chdir=platform init -backend-config="bucket=$STATE_BUCKET"
terraform -chdir=platform apply \
  -target=kubernetes_namespace_v1.django \
  -target=module.jenkins.kubernetes_namespace_v1.jenkins
```

Створіть окремий ключ Jenkins з правом запису лише до GitOps-репозиторію. Для власної копії змініть `source_repo_url`, `gitops_repo_url` і `gitops_ssh_url` у змінних `platform/`. До першої збірки Jenkins чарт GitOps очікує URL і тег образу.

```bash
KEY_DIR=$(mktemp -d)
ssh-keygen -q -t ed25519 -N '' -f "$KEY_DIR/jenkins"
gh repo deploy-key add "$KEY_DIR/jenkins.pub" --title "Jenkins final-project" \
  --allow-write -R oleksii-shcherbak/goit-devops-final-gitops
./scripts/configure-secrets.sh "$KUBECONFIG" "$KEY_DIR/jenkins"
rm -f "$KEY_DIR/jenkins" "$KEY_DIR/jenkins.pub"
rmdir "$KEY_DIR"
terraform -chdir=platform apply
```

Jenkins читає ключ через JCasC і використовує його в `withCredentials` лише для `git push`. Скрипт передає керовані RDS облікові дані та ключ Django в Kubernetes Secret. Terraform outputs містять команди отримання паролів адміністраторів і ARN секрету RDS.

## Перевірка

```bash
for ns in jenkins argocd monitoring; do kubectl get all -n "$ns"; done
terraform -chdir=platform output
kubectl -n jenkins port-forward svc/jenkins 8080:8080
kubectl -n argocd port-forward svc/argocd-server 8081:443
kubectl -n monitoring port-forward svc/grafana 3000:80
kubectl -n monitoring port-forward svc/monitoring-kube-prometheus-prometheus 9090:9090
kubectl -n django port-forward svc/django 8000:80
```

Запускайте кожен port-forward в окремому терміналі з тим самим `KUBECONFIG`. У [Jenkins](http://localhost:8080) натисніть **Build Now** для `django-ci`. Наступні коміти Jenkins підхоплює через SCM polling. Звірте тег коміту в ECR і в `values.yaml` GitOps, а в [Argo CD](https://localhost:8081) перевірте статуси `Synced` і `Healthy`. Створіть нотатку в [Django](http://localhost:8000) і перезавантажте сторінку, щоб перевірити запис і читання з RDS.

У [Prometheus](http://localhost:9090) перевірте `up{namespace="django"}` та `django_http_requests_total`. У [Grafana](http://localhost:3000) відкрийте **Django HTTP Requests**. Команда `kubectl -n django get hpa` показує поточне завантаження CPU і межі масштабування від 2 до 6 реплік.

Для локального запуску без AWS використайте `docker compose -f Django/docker-compose.yaml up --build` і відкрийте [http://localhost](http://localhost).

## Видалення ресурсів

Почніть із застосунку Argo CD та Helm-релізів, поки EKS доступний. RDS у цій лабораторній конфігурації видаляється без фінального знімка.

```bash
kubectl -n argocd delete application django --ignore-not-found --timeout=4m
terraform -chdir=platform destroy
IMAGE_IDS=$(aws ecr list-images --repository-name final-devops --query imageIds --output json)
if [ "$IMAGE_IDS" != '[]' ]; then
  aws ecr batch-delete-image --repository-name final-devops --image-ids "$IMAGE_IDS"
fi
terraform destroy

terraform -chdir=bootstrap apply -var=allow_state_bucket_deletion=true
terraform -chdir=bootstrap destroy -var=allow_state_bucket_deletion=true
```

Останні дві команди дозволяють і виконують видалення версій state з S3 та таблиці DynamoDB. Видаліть тимчасовий deploy key у налаштуваннях GitOps-репозиторію.
