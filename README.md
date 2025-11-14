# Container Security Platform

A comprehensive DevSecOps platform that integrates multiple security tools and practices to provide end-to-end container security. The platform follows a defense-in-depth approach with multiple layers of security controls.

## Features

- **Infrastructure as Code**: Terraform configurations for AWS EKS with security best practices
- **Container Security**: Image scanning with Trivy, signing with Cosign
- **Policy Enforcement**: OPA Gatekeeper admission controllers
- **Secrets Management**: HashiCorp Vault with dynamic secret injection
- **CI/CD Security**: GitHub Actions and Tekton pipelines with security guardrails
- **Compliance**: Automated compliance checks for NIST, SOC 2, GDPR, PCI DSS
- **Monitoring**: Prometheus metrics and structured logging

## Quick Start

1. Clone the repository
```bash
git clone https://github.com/your-org/container-security-platform.git
cd container-security-platform
```

2. Configure AWS CLI
```bash
aws configure
```

3. Deploy infrastructure
```bash
cd infrastructure/terraform
terraform init
terraform plan
terraform apply
```

4. Configure kubectl
```bash
aws eks update-kubeconfig --region us-east-1 --name csp-eks-cluster
```

5. Deploy security components
```bash
helm install gatekeeper gatekeeper/gatekeeper --namespace gatekeeper-system --create-namespace
helm install vault hashicorp/vault --namespace vault --create-namespace --set server.dev.enabled=true
```

## Architecture

The platform consists of multiple security layers:

- **Infrastructure Layer**: AWS EKS with VPC, security groups, and IAM
- **Security Layer**: OPA policies, Vault secrets, Trivy scanning, Cosign signing
- **CI/CD Layer**: Automated pipelines with security checks
- **Observability Layer**: Prometheus monitoring and alerting

## Documentation

- [Architecture Overview](docs/architecture.md)
- [Threat Model](docs/threat_model.md)
- [Setup Guide](docs/setup_guide.md)
- [Compliance Matrix](docs/compliance.md)

## Security Components

### Container Security
- Image vulnerability scanning with Trivy
- Cryptographic signing with Cosign
- Non-root container enforcement
- Resource limit policies

### Infrastructure Security
- Least privilege IAM roles
- Network segmentation
- Encryption at rest and in transit
- Automated security scanning

### Policy Enforcement
- OPA Gatekeeper admission controllers
- Kubernetes security policies
- Automated compliance validation

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run security tests
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.
