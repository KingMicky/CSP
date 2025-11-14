# Setup Guide

## Prerequisites

Before deploying the Container Security Platform, ensure you have the following:

### Required Tools
- AWS CLI (v2.x)
- Terraform (v1.0+)
- kubectl (v1.24+)
- Helm (v3.x)
- Docker (v20.x+)
- Git

### AWS Requirements
- AWS account with appropriate permissions
- IAM user/role with EKS, EC2, VPC, IAM, and ECR permissions
- Default VPC or ability to create VPC resources

### System Requirements
- Linux/macOS/Windows with WSL2
- At least 8GB RAM
- 50GB free disk space
- Internet connectivity

## Quick Start

### 1. Clone Repository
```bash
git clone https://github.com/your-org/container-security-platform.git
cd container-security-platform
```

### 2. Configure AWS
```bash
aws configure
# Enter your AWS Access Key ID, Secret Access Key, and default region
```

### 3. Initialize Terraform
```bash
cd infrastructure/terraform
terraform init
```

### 4. Plan Deployment
```bash
terraform plan -var-file=terraform.tfvars
```

### 5. Deploy Infrastructure
```bash
terraform apply -var-file=terraform.tfvars
```

### 6. Configure kubectl
```bash
aws eks update-kubeconfig --region us-east-1 --name csp-eks-cluster
```

## Detailed Setup

### Infrastructure Deployment

#### Terraform Variables
Create a `terraform.tfvars` file:

```hcl
aws_region = "us-east-1"
environment = "dev"
vpc_cidr = "10.0.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
public_subnets = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
cluster_version = "1.27"
```

#### Deploy VPC Module
```bash
cd infrastructure/modules/vpc
terraform init
terraform apply
```

#### Deploy EKS Cluster
```bash
cd ../..
terraform apply -target=module.eks
```

### Security Components Setup

#### Install OPA Gatekeeper
```bash
helm repo add gatekeeper https://open-policy-agent.github.io/gatekeeper/charts
helm repo update
helm install gatekeeper gatekeeper/gatekeeper \
  --namespace gatekeeper-system \
  --create-namespace \
  --version 3.11.0
```

#### Deploy OPA Policies
```bash
kubectl apply -f kubernetes/opa-policies/
```

#### Install HashiCorp Vault
```bash
helm repo add hashicorp https://helm.releases.hashicorp.com
helm repo update
helm install vault hashicorp/vault \
  --namespace vault \
  --create-namespace \
  --set server.dev.enabled=true
```

#### Configure Vault
```bash
kubectl apply -f kubernetes/vault/
```

### CI/CD Setup

#### GitHub Actions
1. Add repository secrets:
   - `AWS_ACCESS_KEY_ID`
   - `AWS_SECRET_ACCESS_KEY`
   - `AWS_REGION`
   - `ECR_REGISTRY`

2. Configure branch protection rules

#### Tekton Pipelines
```bash
kubectl apply -f https://storage.googleapis.com/tekton-releases/pipeline/latest/release.yaml
kubectl apply -f ci-cd/tekton/
```

### Application Deployment

#### Build and Push Images
```bash
# Build application
docker build -t csp-app:latest .

# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com

# Tag and push
docker tag csp-app:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/csp-repo:latest
docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/csp-repo:latest
```

#### Deploy Applications
```bash
kubectl apply -f kubernetes/workloads/
```

### Security Tools Setup

#### Trivy Installation
```bash
# Install Trivy CLI
curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin

# Configure scanning
kubectl apply -f security/trivy/
```

#### Cosign Setup
```bash
# Install Cosign
curl -O -L "https://github.com/sigstore/cosign/releases/latest/download/cosign-linux-amd64"
sudo mv cosign-linux-amd64 /usr/local/bin/cosign
sudo chmod +x /usr/local/bin/cosign

# Initialize signing
bash security/cosign/cosign-setup.sh
```

## Verification

### Infrastructure Verification
```bash
# Check cluster status
kubectl get nodes
kubectl get pods --all-namespaces

# Verify AWS resources
aws eks describe-cluster --name csp-eks-cluster
aws ec2 describe-vpcs --filters Name=tag:Name,Values=csp-vpc
```

### Security Verification
```bash
# Check OPA policies
kubectl get constrainttemplates
kubectl get constraints

# Verify Vault
kubectl get pods -n vault
kubectl exec -n vault vault-0 -- vault status
```

### Application Verification
```bash
# Check deployments
kubectl get deployments
kubectl get services

# Test application
curl http://<load-balancer-url>/api/v1/health
curl http://<load-balancer-url>/api/v1/welcome
```

## Troubleshooting

### Common Issues

#### EKS Cluster Creation Fails
```bash
# Check IAM permissions
aws sts get-caller-identity

# Verify VPC resources
aws ec2 describe-subnets --filters Name=vpc-id,Values=<vpc-id>
```

#### kubectl Connection Issues
```bash
# Update kubeconfig
aws eks update-kubeconfig --region us-east-1 --name csp-eks-cluster

# Check cluster connectivity
kubectl cluster-info
```

#### Image Pull Errors
```bash
# Check ECR permissions
aws ecr describe-repositories

# Verify image exists
aws ecr list-images --repository-name csp-repo
```

### Logs and Debugging

#### View Application Logs
```bash
kubectl logs -f deployment/csp-app
```

#### Check Security Events
```bash
kubectl logs -n gatekeeper-system -f deployment/gatekeeper-controller-manager
```

#### Monitor Vault
```bash
kubectl logs -n vault -f deployment/vault-agent-injector
```

## Security Hardening

### Network Security
```bash
# Enable network policies
kubectl apply -f kubernetes/network-policies/

# Configure security groups
aws ec2 authorize-security-group-ingress --group-id <sg-id> --protocol tcp --port 443 --cidr 0.0.0.0/0
```

### Access Control
```bash
# Create RBAC roles
kubectl apply -f kubernetes/rbac/

# Configure AWS IAM roles
aws iam create-role --role-name EKSNodeRole --assume-role-policy-document file://node-trust-policy.json
```

### Monitoring Setup
```bash
# Install Prometheus
helm install prometheus prometheus-community/prometheus --namespace monitoring --create-namespace

# Configure alerting
kubectl apply -f kubernetes/monitoring/
```

## Cleanup

### Remove Applications
```bash
kubectl delete -f kubernetes/workloads/
```

### Remove Security Components
```bash
helm uninstall gatekeeper -n gatekeeper-system
helm uninstall vault -n vault
```

### Destroy Infrastructure
```bash
cd infrastructure/terraform
terraform destroy
```

## Support

For issues and questions:
- Check the troubleshooting section
- Review AWS documentation
- Open GitHub issues
- Contact the security team
