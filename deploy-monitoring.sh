#!/bin/bash

# Monitoring Deployment Script
# Deploys Prometheus, Grafana, and Splunk for different environments

ENVIRONMENT=$1
ACTION=${2:-install}

# Validate environment
if [[ ! "$ENVIRONMENT" =~ ^(dev|stage|prod)$ ]]; then
    echo "Error: Environment must be 'dev', 'stage', or 'prod'"
    echo "Usage: $0 [dev|stage|prod] [install|upgrade|uninstall|status]"
    exit 1
fi

# Set environment-specific variables
case $ENVIRONMENT in
    "dev")
        NAMESPACE="development"
        PROMETHEUS_RELEASE="prometheus-dev"
        GRAFANA_RELEASE="grafana-dev"
        SPLUNK_RELEASE="splunk-dev"
        ;;
    "stage")
        NAMESPACE="staging"
        PROMETHEUS_RELEASE="prometheus-stage"
        GRAFANA_RELEASE="grafana-stage"
        SPLUNK_RELEASE="splunk-stage"
        ;;
    "prod")
        NAMESPACE="production"
        PROMETHEUS_RELEASE="prometheus-prod"
        GRAFANA_RELEASE="grafana-prod"
        SPLUNK_RELEASE="splunk-prod"
        ;;
esac

echo "🔍 Managing monitoring stack for $ENVIRONMENT environment..."
echo "Namespace: $NAMESPACE"
echo "Action: $ACTION"
echo "----------------------------------------"

# Function to install monitoring stack
install_monitoring() {
    echo "📊 Installing Prometheus..."
    helm install $PROMETHEUS_RELEASE prometheus-community/kube-prometheus-stack \
        -f monitoring/prometheus/values-$ENVIRONMENT.yaml \
        --namespace $NAMESPACE \
        --create-namespace

    echo "📈 Installing Grafana..."
    if [ "$ENVIRONMENT" != "dev" ]; then
        helm install $GRAFANA_RELEASE grafana/grafana \
            -f monitoring/grafana/values-$ENVIRONMENT.yaml \
            --namespace $NAMESPACE \
            --create-namespace
    fi

    echo "🔍 Installing Splunk..."
    helm install $SPLUNK_RELEASE splunk/splunk-connect-for-kubernetes \
        -f monitoring/splunk/values-$ENVIRONMENT.yaml \
        --namespace $NAMESPACE \
        --create-namespace
}

# Function to upgrade monitoring stack
upgrade_monitoring() {
    echo "📊 Upgrading Prometheus..."
    helm upgrade $PROMETHEUS_RELEASE prometheus-community/kube-prometheus-stack \
        -f monitoring/prometheus/values-$ENVIRONMENT.yaml \
        --namespace $NAMESPACE

    echo "📈 Upgrading Grafana..."
    if [ "$ENVIRONMENT" != "dev" ]; then
        helm upgrade $GRAFANA_RELEASE grafana/grafana \
            -f monitoring/grafana/values-$ENVIRONMENT.yaml \
            --namespace $NAMESPACE
    fi

    echo "🔍 Upgrading Splunk..."
    helm upgrade $SPLUNK_RELEASE splunk/splunk-connect-for-kubernetes \
        -f monitoring/splunk/values-$ENVIRONMENT.yaml \
        --namespace $NAMESPACE
}

# Function to uninstall monitoring stack
uninstall_monitoring() {
    echo "📊 Uninstalling Prometheus..."
    helm uninstall $PROMETHEUS_RELEASE --namespace $NAMESPACE

    echo "📈 Uninstalling Grafana..."
    if [ "$ENVIRONMENT" != "dev" ]; then
        helm uninstall $GRAFANA_RELEASE --namespace $NAMESPACE
    fi

    echo "🔍 Uninstalling Splunk..."
    helm uninstall $SPLUNK_RELEASE --namespace $NAMESPACE
}

# Function to show status
show_status() {
    echo "📊 Prometheus Status:"
    helm status $PROMETHEUS_RELEASE --namespace $NAMESPACE 2>/dev/null || echo "❌ Not installed"
    
    echo ""
    echo "📈 Grafana Status:"
    if [ "$ENVIRONMENT" != "dev" ]; then
        helm status $GRAFANA_RELEASE --namespace $NAMESPACE 2>/dev/null || echo "❌ Not installed"
    else
        echo "ℹ️  Grafana is integrated with Prometheus in dev environment"
    fi
    
    echo ""
    echo "🔍 Splunk Status:"
    helm status $SPLUNK_RELEASE --namespace $NAMESPACE 2>/dev/null || echo "❌ Not installed"
    
    echo ""
    echo "🚀 Running Pods:"
    kubectl get pods -n $NAMESPACE | grep -E "(prometheus|grafana|splunk|alertmanager)"
}

# Execute action
case $ACTION in
    "install")
        install_monitoring
        ;;
    "upgrade")
        upgrade_monitoring
        ;;
    "uninstall")
        uninstall_monitoring
        ;;
    "status")
        show_status
        ;;
    *)
        echo "Error: Action must be 'install', 'upgrade', 'uninstall', or 'status'"
        exit 1
        ;;
esac

if [ $? -eq 0 ] && [ "$ACTION" != "uninstall" ] && [ "$ACTION" != "status" ]; then
    echo ""
    echo "✅ Monitoring deployment completed successfully!"
    echo ""
    echo "🔗 Access Information:"
    echo ""
    
    if [ "$ENVIRONMENT" == "dev" ]; then
        echo "Grafana (via Prometheus stack):"
        echo "  kubectl port-forward -n $NAMESPACE svc/prometheus-dev-grafana 3000:80"
        echo "  Access: http://localhost:3000"
        echo "  Password: kubectl get secret prometheus-dev-grafana -n $NAMESPACE -o jsonpath='{.data.admin-password}' | base64 -d"
    else
        echo "Grafana:"
        echo "  kubectl port-forward -n $NAMESPACE svc/$GRAFANA_RELEASE 3000:80"
        echo "  Password: kubectl get secret $GRAFANA_RELEASE -n $NAMESPACE -o jsonpath='{.data.admin-password}' | base64 -d"
    fi
    
    echo ""
    echo "Prometheus:"
    echo "  kubectl port-forward -n $NAMESPACE svc/$PROMETHEUS_RELEASE-kube-prom-prometheus 9090:9090"
    echo "  Access: http://localhost:9090"
    
    echo ""
    echo "AlertManager:"
    echo "  kubectl port-forward -n $NAMESPACE svc/$PROMETHEUS_RELEASE-kube-prom-alertmanager 9093:9093"
    echo "  Access: http://localhost:9093"
    
    echo ""
    echo "📊 To check all monitoring resources:"
    echo "  kubectl get all -n $NAMESPACE"
fi
