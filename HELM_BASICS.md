# Helm Chart Structure and Concepts

## What is Helm?

Helm is the package manager for Kubernetes. It helps you manage Kubernetes applications through "charts" - pre-configured Kubernetes resources.

## Chart Structure

When you run `helm create sample-app`, it creates a directory with the following structure:

```
sample-app/
├── Chart.yaml          # Metadata about the chart
├── charts/              # Dependency charts go here
├── templates/           # Kubernetes manifest templates
│   ├── _helpers.tpl    # Template helpers
│   ├── deployment.yaml # Deployment template
│   ├── hpa.yaml        # Horizontal Pod Autoscaler template
│   ├── ingress.yaml    # Ingress template
│   ├── NOTES.txt       # Instructions displayed after installation
│   ├── service.yaml    # Service template
│   ├── serviceaccount.yaml # Service Account template
│   └── tests/          # Test templates
│       └── test-connection.yaml
└── values.yaml         # Default configuration values
```

## Key Files Explained

### 1. Chart.yaml
Contains metadata about your chart (name, version, description, etc.)

### 2. values.yaml
Default configuration values that can be overridden during installation

### 3. templates/
Contains Go template files that generate Kubernetes manifests

### 4. _helpers.tpl
Contains reusable template snippets and functions

## Core Concepts

### Templates
- Use Go template syntax with Helm-specific functions
- Access values using `.Values.keyname`
- Use `{{ }}` for template directives
- Use `{{- }}` to trim whitespace

### Values
- Can be overridden with `--set` flag or custom values files
- Organized in a hierarchical structure
- Support different data types (strings, numbers, booleans, arrays, objects)

### Release
- An instance of a chart running in a Kubernetes cluster
- Each release has a unique name and revision number

## Common Helm Commands

```bash
# Create a new chart
helm create my-chart

# Install a chart
helm install my-release ./my-chart

# Upgrade a release
helm upgrade my-release ./my-chart

# List releases
helm list

# Uninstall a release
helm uninstall my-release

# Dry run (see what would be generated)
helm install my-release ./my-chart --dry-run --debug

# Override values
helm install my-release ./my-chart --set image.tag=v2.0.0

# Use custom values file
helm install my-release ./my-chart -f custom-values.yaml
```

## Next Steps

1. Examine the generated files in `sample-app/`
2. Modify `values.yaml` to change configuration
3. Use `helm template` to see generated manifests
4. Try installing the chart in a Kubernetes cluster
5. Create your own custom chart from scratch
