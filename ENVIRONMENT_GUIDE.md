# Multi-Environment Helm Deployment Guide

## Overview

This project demonstrates how to manage Helm charts across multiple environments (dev, stage, prod) using environment-specific values files.

## Environment Configuration

### Development (`environments/dev/values.yaml`)
- **Replicas**: 1 (minimal resources)
- **Image**: `nginx:latest` (always pull latest)
- **Service**: NodePort (30080) for local access
- **Ingress**: `sample-app.dev.local`
- **Resources**: Low CPU/Memory limits
- **Environment Variables**: DEBUG_MODE=true, LOG_LEVEL=debug
- **Autoscaling**: Disabled

### Staging (`environments/stage/values.yaml`)
- **Replicas**: 2 (moderate availability)
- **Image**: `nginx:1.25` (stable version)
- **Service**: ClusterIP
- **Ingress**: `sample-app.staging.example.com` with TLS
- **Resources**: Moderate CPU/Memory limits
- **Environment Variables**: DEBUG_MODE=false, LOG_LEVEL=info
- **Autoscaling**: Enabled (2-5 replicas)
- **Pod Disruption Budget**: Enabled

### Production (`environments/prod/values.yaml`)
- **Replicas**: 3 (high availability)
- **Image**: `nginx:1.25.3` (pinned version)
- **Service**: ClusterIP
- **Ingress**: `sample-app.example.com` with production TLS
- **Resources**: High CPU/Memory limits
- **Environment Variables**: DEBUG_MODE=false, LOG_LEVEL=warn
- **Autoscaling**: Enabled (3-10 replicas)
- **Security**: Enhanced security contexts, pod anti-affinity
- **Pod Disruption Budget**: Minimum 2 available

## Deployment Commands

### Using Helm Directly

```bash
# Development
helm install sample-app-dev ./sample-app -f environments/dev/values.yaml

# Staging
helm install sample-app-stage ./sample-app -f environments/stage/values.yaml

# Production
helm install sample-app-prod ./sample-app -f environments/prod/values.yaml
```

### Using the Deployment Script

```bash
# Make script executable
chmod +x deploy.sh

# Deploy to development
./deploy.sh dev install

# Deploy to staging
./deploy.sh stage install

# Deploy to production
./deploy.sh prod install

# Upgrade environments
./deploy.sh dev upgrade
./deploy.sh stage upgrade
./deploy.sh prod upgrade

# Dry run (see what would be deployed)
./deploy.sh dev dry-run
```

## Management Commands

### List All Releases
```bash
helm list
```

### Check Status
```bash
helm status sample-app-dev
helm status sample-app-stage
helm status sample-app-prod
```

### View Deployed Resources
```bash
# All pods for sample-app
kubectl get pods -l app.kubernetes.io/name=sample-app

# Specific environment
kubectl get all -l app.kubernetes.io/instance=sample-app-dev
kubectl get all -l app.kubernetes.io/instance=sample-app-stage
kubectl get all -l app.kubernetes.io/instance=sample-app-prod
```

### Upgrade Deployments
```bash
# After modifying values files or chart templates
helm upgrade sample-app-dev ./sample-app -f environments/dev/values.yaml
helm upgrade sample-app-stage ./sample-app -f environments/stage/values.yaml
helm upgrade sample-app-prod ./sample-app -f environments/prod/values.yaml
```

### Rollback Deployments
```bash
# Rollback to previous version
helm rollback sample-app-prod 1

# View rollback history
helm history sample-app-prod
```

### Uninstall Deployments
```bash
helm uninstall sample-app-dev
helm uninstall sample-app-stage
helm uninstall sample-app-prod

# Or using the script
./deploy.sh dev uninstall
./deploy.sh stage uninstall
./deploy.sh prod uninstall
```

## Template Testing

### Dry Run
```bash
helm install test-release ./sample-app -f environments/dev/values.yaml --dry-run --debug
```

### Template Rendering
```bash
helm template sample-app-dev ./sample-app -f environments/dev/values.yaml
```

## Best Practices

1. **Version Pinning**: Use specific image tags in staging and production
2. **Resource Limits**: Set appropriate CPU/Memory limits for each environment
3. **Security**: Enable security contexts and pod security policies in production
4. **Monitoring**: Add environment-specific monitoring and alerting
5. **Secrets**: Use Kubernetes secrets for sensitive data (not covered in this example)
6. **Namespaces**: Consider using separate namespaces for each environment
7. **GitOps**: Store values files in version control and use CI/CD pipelines

## Troubleshooting

### Common Issues

1. **Pod Disruption Budget Error**: Fixed by checking if the value exists before accessing
2. **Namespace Issues**: Ensure target namespace exists or use `--create-namespace`
3. **Resource Conflicts**: Use different release names for different environments
4. **Image Pull Issues**: Check image tags and registry accessibility

### Debugging Commands

```bash
# Check pod logs
kubectl logs -l app.kubernetes.io/instance=sample-app-dev

# Describe pod issues
kubectl describe pod -l app.kubernetes.io/instance=sample-app-dev

# View Helm values
helm get values sample-app-dev

# View deployed manifests
helm get manifest sample-app-dev
```

## Next Steps

1. Add monitoring and logging configurations
2. Implement CI/CD pipelines for automated deployments
3. Add database configurations for different environments
4. Implement proper secret management
5. Add environment-specific network policies
6. Configure backup and disaster recovery procedures
