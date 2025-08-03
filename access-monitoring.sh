#!/bin/bash

# Port forwarding script for monitoring tools access
# Usage: ./access-monitoring.sh [dev|stage|prod] [grafana|prometheus|alertmanager|all]

ENVIRONMENT=$1
SERVICE=${2:-all}

# Validate environment
if [[ ! "$ENVIRONMENT" =~ ^(dev|stage|prod)$ ]]; then
    echo "Error: Environment must be 'dev', 'stage', or 'prod'"
    echo "Usage: $0 [dev|stage|prod] [grafana|prometheus|alertmanager|all]"
    exit 1
fi

# Set environment-specific variables
case $ENVIRONMENT in
    "dev")
        NAMESPACE="development"
        PROMETHEUS_RELEASE="prometheus-dev"
        GRAFANA_RELEASE="prometheus-dev-grafana"  # Grafana is part of prometheus stack in dev
        ;;
    "stage")
        NAMESPACE="staging"
        PROMETHEUS_RELEASE="prometheus-stage"
        GRAFANA_RELEASE="grafana-stage"
        ;;
    "prod")
        NAMESPACE="production"
        PROMETHEUS_RELEASE="prometheus-prod"
        GRAFANA_RELEASE="grafana-prod"
        ;;
esac

echo "🔗 Setting up access to monitoring tools for $ENVIRONMENT environment..."
echo "Namespace: $NAMESPACE"
echo "----------------------------------------"

# Function to start port forwarding in background
start_port_forward() {
    local service_name=$1
    local local_port=$2
    local service_port=$3
    local display_name=$4
    
    echo "🚀 Starting port forward for $display_name..."
    echo "   kubectl port-forward -n $NAMESPACE svc/$service_name $local_port:$service_port"
    
    # Kill any existing port forwards on this port
    lsof -ti:$local_port | xargs kill -9 2>/dev/null || true
    
    # Start port forwarding in background
    kubectl port-forward -n $NAMESPACE svc/$service_name $local_port:$service_port > /dev/null 2>&1 &
    
    # Store PID for cleanup
    echo $! >> /tmp/monitoring_pids_$ENVIRONMENT.txt
    
    sleep 2
    
    if lsof -ti:$local_port > /dev/null; then
        echo "✅ $display_name accessible at: http://localhost:$local_port"
    else
        echo "❌ Failed to start port forward for $display_name"
    fi
}

# Function to show access information
show_access_info() {
    echo ""
    echo "🔐 Access Information:"
    echo "----------------------------------------"
    
    if [[ "$SERVICE" == "grafana" || "$SERVICE" == "all" ]]; then
        echo "📈 Grafana:"
        echo "   URL: http://localhost:3000"
        echo "   Username: admin"
        if [ "$ENVIRONMENT" == "dev" ]; then
            echo "   Password: dev-admin-123"
        else
            echo "   Password: kubectl get secret $GRAFANA_RELEASE -n $NAMESPACE -o jsonpath='{.data.admin-password}' | base64 -d"
        fi
        echo ""
    fi
    
    if [[ "$SERVICE" == "prometheus" || "$SERVICE" == "all" ]]; then
        echo "📊 Prometheus:"
        echo "   URL: http://localhost:9090"
        echo "   No authentication required"
        echo ""
    fi
    
    if [[ "$SERVICE" == "alertmanager" || "$SERVICE" == "all" ]]; then
        echo "🚨 AlertManager:"
        echo "   URL: http://localhost:9093"
        echo "   No authentication required"
        echo ""
    fi
}

# Function to stop all port forwards
stop_port_forwards() {
    if [ -f /tmp/monitoring_pids_$ENVIRONMENT.txt ]; then
        echo "🛑 Stopping existing port forwards..."
        while read pid; do
            kill $pid 2>/dev/null || true
        done < /tmp/monitoring_pids_$ENVIRONMENT.txt
        rm /tmp/monitoring_pids_$ENVIRONMENT.txt
    fi
}

# Cleanup function
cleanup() {
    echo ""
    echo "🧹 Cleaning up port forwards..."
    stop_port_forwards
    exit 0
}

# Set up signal handlers
trap cleanup SIGINT SIGTERM

# Stop existing port forwards
stop_port_forwards

# Create new PID file
touch /tmp/monitoring_pids_$ENVIRONMENT.txt

# Start port forwarding based on service selection
case $SERVICE in
    "grafana")
        start_port_forward "$GRAFANA_RELEASE" "3000" "80" "Grafana"
        ;;
    "prometheus")
        start_port_forward "$PROMETHEUS_RELEASE-kube-promet-prometheus" "9090" "9090" "Prometheus"
        ;;
    "alertmanager")
        start_port_forward "$PROMETHEUS_RELEASE-kube-promet-alertmanager" "9093" "9093" "AlertManager"
        ;;
    "all")
        start_port_forward "$GRAFANA_RELEASE" "3000" "80" "Grafana"
        start_port_forward "$PROMETHEUS_RELEASE-kube-promet-prometheus" "9090" "9090" "Prometheus"
        start_port_forward "$PROMETHEUS_RELEASE-kube-promet-alertmanager" "9093" "9093" "AlertManager"
        ;;
    *)
        echo "Error: Service must be 'grafana', 'prometheus', 'alertmanager', or 'all'"
        exit 1
        ;;
esac

show_access_info

echo "💡 Tips:"
echo "   - Press Ctrl+C to stop all port forwards"
echo "   - Run 'lsof -i :PORT' to check if a port is in use"
echo "   - Use 'kubectl get pods -n $NAMESPACE' to check pod status"
echo ""
echo "⏳ Port forwards are running. Press Ctrl+C to stop..."

# Keep script running
while true; do
    sleep 30
    # Check if port forwards are still running
    if [ -f /tmp/monitoring_pids_$ENVIRONMENT.txt ]; then
        active_pids=0
        while read pid; do
            if kill -0 $pid 2>/dev/null; then
                ((active_pids++))
            fi
        done < /tmp/monitoring_pids_$ENVIRONMENT.txt
        
        if [ $active_pids -eq 0 ]; then
            echo "❌ All port forwards have stopped. Exiting..."
            break
        fi
    else
        break
    fi
done
