# Monitoring Access Guide

## Quick Access Commands

### Development Environment

#### Grafana
```bash
# Start port forwarding (run in background)
kubectl port-forward -n development svc/prometheus-dev-grafana 3000:80 &

# Access: http://localhost:3000
# Username: admin
# Password: dev-admin-123
```

#### Prometheus
```bash
# Start port forwarding
kubectl port-forward -n development svc/prometheus-dev-kube-promet-prometheus 9090:9090 &

# Access: http://localhost:9090
```

#### AlertManager
```bash
# Start port forwarding
kubectl port-forward -n development svc/prometheus-dev-kube-promet-alertmanager 9093:9093 &

# Access: http://localhost:9093
```

### Staging Environment

#### Grafana
```bash
# Get password first
kubectl get secret grafana-stage -n staging -o jsonpath='{.data.admin-password}' | base64 -d && echo

# Start port forwarding
kubectl port-forward -n staging svc/grafana-stage 3001:80 &

# Access: http://localhost:3001
# Username: admin
# Password: (from command above)
```

#### Prometheus
```bash
kubectl port-forward -n staging svc/prometheus-stage-kube-promet-prometheus 9091:9090 &
# Access: http://localhost:9091
```

#### AlertManager
```bash
kubectl port-forward -n staging svc/prometheus-stage-kube-promet-alertmanager 9094:9093 &
# Access: http://localhost:9094
```

## One-Line Access Commands

### Start All Dev Monitoring
```bash
kubectl port-forward -n development svc/prometheus-dev-grafana 3000:80 > /dev/null 2>&1 & \
kubectl port-forward -n development svc/prometheus-dev-kube-promet-prometheus 9090:9090 > /dev/null 2>&1 & \
kubectl port-forward -n development svc/prometheus-dev-kube-promet-alertmanager 9093:9093 > /dev/null 2>&1 & \
echo "✅ All dev monitoring accessible:"
echo "📈 Grafana: http://localhost:3000 (admin/dev-admin-123)"
echo "📊 Prometheus: http://localhost:9090"
echo "🚨 AlertManager: http://localhost:9093"
```

### Start All Staging Monitoring
```bash
kubectl port-forward -n staging svc/grafana-stage 3001:80 > /dev/null 2>&1 & \
kubectl port-forward -n staging svc/prometheus-stage-kube-promet-prometheus 9091:9090 > /dev/null 2>&1 & \
kubectl port-forward -n staging svc/prometheus-stage-kube-promet-alertmanager 9094:9093 > /dev/null 2>&1 & \
echo "✅ All staging monitoring accessible:"
echo "📈 Grafana: http://localhost:3001"
echo "📊 Prometheus: http://localhost:9091"
echo "🚨 AlertManager: http://localhost:9094"
echo "🔑 Grafana password: kubectl get secret grafana-stage -n staging -o jsonpath='{.data.admin-password}' | base64 -d"
```

## Stop All Port Forwards
```bash
# Kill all kubectl port-forward processes
pkill -f "kubectl port-forward"

# Or more specifically:
ps aux | grep "kubectl port-forward" | grep -v grep | awk '{print $2}' | xargs kill
```

## Checking What's Running
```bash
# Check active port forwards
ps aux | grep "kubectl port-forward"

# Check what's listening on ports
lsof -i :3000  # Grafana dev
lsof -i :3001  # Grafana staging
lsof -i :9090  # Prometheus dev
lsof -i :9091  # Prometheus staging
lsof -i :9093  # AlertManager dev
lsof -i :9094  # AlertManager staging
```

## Useful Monitoring Queries

### Prometheus Queries
```promql
# CPU usage by pod
rate(container_cpu_usage_seconds_total[5m])

# Memory usage by pod
container_memory_usage_bytes

# HTTP requests rate
rate(nginx_http_requests_total[5m])

# Pod restart count
kube_pod_restart_policy
```

### Grafana Dashboards
- Navigate to "+" → Import
- Use dashboard ID: 6417 (Kubernetes Cluster Monitoring)
- Use dashboard ID: 8588 (1 Node Exporter for Prometheus)

## Troubleshooting

### Pods not accessible
```bash
kubectl get pods -n development
kubectl get svc -n development
kubectl describe pod <pod-name> -n development
```

### Port already in use
```bash
lsof -ti:3000 | xargs kill -9  # Kill process on port 3000
```

### Check logs
```bash
kubectl logs -f deployment/prometheus-dev-grafana -n development
kubectl logs -f deployment/sample-app-dev
```
