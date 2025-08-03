#!/bin/bash

# Deployment script for sample-app across environments
# Usage: ./deploy.sh [dev|stage|prod] [install|upgrade|uninstall]

ENVIRONMENT=$1
ACTION=${2:-install}
CHART_PATH="./sample-app"

# Validate environment
if [[ ! "$ENVIRONMENT" =~ ^(dev|stage|prod)$ ]]; then
    echo "Error: Environment must be 'dev', 'stage', or 'prod'"
    echo "Usage: $0 [dev|stage|prod] [install|upgrade|uninstall]"
    exit 1
fi

# Set environment-specific variables
case $ENVIRONMENT in
    "dev")
        RELEASE_NAME="sample-app-dev"
        NAMESPACE="development"
        VALUES_FILE="environments/dev/values.yaml"
        ;;
    "stage")
        RELEASE_NAME="sample-app-stage"
        NAMESPACE="staging"
        VALUES_FILE="environments/stage/values.yaml"
        ;;
    "prod")
        RELEASE_NAME="sample-app-prod"
        NAMESPACE="production"
        VALUES_FILE="environments/prod/values.yaml"
        ;;
esac

echo "🚀 Deploying to $ENVIRONMENT environment..."
echo "Release: $RELEASE_NAME"
echo "Namespace: $NAMESPACE"
echo "Values: $VALUES_FILE"
echo "Action: $ACTION"
echo "----------------------------------------"

# Create namespace if it doesn't exist
kubectl create namespace $NAMESPACE --dry-run=client -o yaml | kubectl apply -f -

case $ACTION in
    "install")
        helm install $RELEASE_NAME $CHART_PATH \
            --namespace $NAMESPACE \
            --values $VALUES_FILE \
            --create-namespace
        ;;
    "upgrade")
        helm upgrade $RELEASE_NAME $CHART_PATH \
            --namespace $NAMESPACE \
            --values $VALUES_FILE
        ;;
    "uninstall")
        helm uninstall $RELEASE_NAME --namespace $NAMESPACE
        ;;
    "dry-run")
        helm install $RELEASE_NAME $CHART_PATH \
            --namespace $NAMESPACE \
            --values $VALUES_FILE \
            --dry-run --debug
        ;;
    *)
        echo "Error: Action must be 'install', 'upgrade', 'uninstall', or 'dry-run'"
        exit 1
        ;;
esac

if [ $? -eq 0 ] && [ "$ACTION" != "uninstall" ]; then
    echo "✅ Deployment completed successfully!"
    echo ""
    echo "To check the status:"
    echo "  helm status $RELEASE_NAME -n $NAMESPACE"
    echo ""
    echo "To see the resources:"
    echo "  kubectl get all -n $NAMESPACE"
else
    echo "❌ Deployment failed or completed with warnings"
fi
