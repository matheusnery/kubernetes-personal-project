# DataPlatform Kubernetes Setup Script
# This script automates the setup of our local Kubernetes development environment

param(
    [Parameter(HelpMessage="Cluster name")]
    [string]$ClusterName = "dataplatform",
    
    [Parameter(HelpMessage="Skip cluster creation if already exists")]
    [switch]$SkipIfExists,
    
    [Parameter(HelpMessage="Install ingress controller")]
    [switch]$InstallIngress = $true,
    
    [Parameter(HelpMessage="Verbose output")]
    [switch]$Verbose
)

# Colors for output
$Red = "Red"
$Green = "Green"
$Yellow = "Yellow"
$Blue = "Cyan"

function Write-Status {
    param([string]$Message, [string]$Color = "White")
    Write-Host "🚀 $Message" -ForegroundColor $Color
}

function Write-Error-Custom {
    param([string]$Message)
    Write-Host "❌ $Message" -ForegroundColor $Red
}

function Write-Success {
    param([string]$Message)
    Write-Host "✅ $Message" -ForegroundColor $Green
}

function Write-Warning-Custom {
    param([string]$Message)
    Write-Host "⚠️  $Message" -ForegroundColor $Yellow
}

# Check prerequisites
Write-Status "Checking prerequisites..." $Blue

# Check if Docker is running
try {
    $dockerInfo = docker info 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Error-Custom "Docker is not running. Please start Docker Desktop and try again."
        exit 1
    }
    Write-Success "Docker is running"
} catch {
    Write-Error-Custom "Docker is not installed or not accessible. Please install Docker Desktop."
    exit 1
}

# Check if kind is installed
try {
    $kindVersion = kind version 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Error-Custom "kind is not installed. Please install kind first."
        Write-Host "Install via Chocolatey: choco install kind" -ForegroundColor $Yellow
        Write-Host "Or download from: https://kind.sigs.k8s.io/docs/user/quick-start/#installation" -ForegroundColor $Yellow
        exit 1
    }
    Write-Success "kind is installed: $kindVersion"
} catch {
    Write-Error-Custom "kind command failed"
    exit 1
}

# Check if kubectl is installed
try {
    $kubectlVersion = kubectl version --client --short 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Warning-Custom "kubectl is not installed. Installing via kind..."
        # kind can provide kubectl functionality, but it's better to have it separately
    } else {
        Write-Success "kubectl is installed"
    }
} catch {
    Write-Warning-Custom "kubectl not found, but kind can provide kubectl functionality"
}

# Check if cluster already exists
$existingClusters = kind get clusters 2>$null
if ($existingClusters -contains $ClusterName) {
    if ($SkipIfExists) {
        Write-Warning-Custom "Cluster '$ClusterName' already exists, skipping creation"
        $skipCreation = $true
    } else {
        $response = Read-Host "Cluster '$ClusterName' already exists. Delete and recreate? (y/N)"
        if ($response -eq "y" -or $response -eq "Y") {
            Write-Status "Deleting existing cluster..." $Yellow
            kind delete cluster --name $ClusterName
            if ($LASTEXITCODE -ne 0) {
                Write-Error-Custom "Failed to delete existing cluster"
                exit 1
            }
            Write-Success "Existing cluster deleted"
        } else {
            Write-Status "Using existing cluster" $Yellow
            $skipCreation = $true
        }
    }
}

# Create cluster if needed
if (-not $skipCreation) {
    Write-Status "Creating Kubernetes cluster '$ClusterName'..." $Blue
    
    # Ensure config file exists
    $configPath = Join-Path $PSScriptRoot "..\k8s\kind-config.yaml"
    if (-not (Test-Path $configPath)) {
        Write-Error-Custom "Configuration file not found at: $configPath"
        exit 1
    }
    
    # Create directories for persistent volumes
    Write-Status "Creating directories for persistent volumes..." $Blue
    $dirs = @("/tmp/kind-dataplatform", "/tmp/kind-dataplatform-worker1", "/tmp/kind-dataplatform-worker2")
    foreach ($dir in $dirs) {
        if (-not (Test-Path $dir)) {
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
            Write-Success "Created directory: $dir"
        }
    }
    
    # Create the cluster
    $kindCmd = "kind create cluster --config `"$configPath`" --name $ClusterName"
    if ($Verbose) {
        $kindCmd += " --verbosity=1"
    }
    
    Write-Status "Running: $kindCmd" $Blue
    Invoke-Expression $kindCmd
    
    if ($LASTEXITCODE -ne 0) {
        Write-Error-Custom "Failed to create cluster"
        exit 1
    }
    
    Write-Success "Cluster '$ClusterName' created successfully!"
}

# Verify cluster
Write-Status "Verifying cluster..." $Blue
kubectl cluster-info --context kind-$ClusterName
if ($LASTEXITCODE -ne 0) {
    Write-Error-Custom "Failed to connect to cluster"
    exit 1
}

# Check nodes
Write-Status "Checking nodes..." $Blue
$nodes = kubectl get nodes --no-headers 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Error-Custom "Failed to get nodes"
    exit 1
}

$nodeCount = ($nodes | Measure-Object).Count
Write-Success "Found $nodeCount nodes:"
kubectl get nodes

# Install NGINX Ingress Controller if requested
if ($InstallIngress) {
    Write-Status "Installing NGINX Ingress Controller..." $Blue
    
    kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
    
    if ($LASTEXITCODE -ne 0) {
        Write-Error-Custom "Failed to install ingress controller"
        exit 1
    }
    
    Write-Status "Waiting for ingress controller to be ready..." $Yellow
    kubectl wait --namespace ingress-nginx --for=condition=ready pod --selector=app.kubernetes.io/component=controller --timeout=300s
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Ingress controller is ready!"
    } else {
        Write-Warning-Custom "Ingress controller installation may still be in progress"
        Write-Host "Check status with: kubectl get pods -n ingress-nginx" -ForegroundColor $Yellow
    }
}

# Final verification
Write-Status "Running final verification..." $Blue

Write-Host "`n📊 Cluster Summary:" -ForegroundColor $Blue
Write-Host "===================" -ForegroundColor $Blue
kubectl get nodes -o wide

Write-Host "`n🌐 Services:" -ForegroundColor $Blue
Write-Host "============" -ForegroundColor $Blue
kubectl get svc -A

Write-Host "`n🎯 Access Information:" -ForegroundColor $Blue
Write-Host "=====================" -ForegroundColor $Blue
Write-Host "Cluster Name: $ClusterName" -ForegroundColor $Green
Write-Host "Context: kind-$ClusterName" -ForegroundColor $Green
Write-Host "HTTP Ingress: http://localhost" -ForegroundColor $Green
Write-Host "HTTPS Ingress: https://localhost" -ForegroundColor $Green

Write-Host "`n🔧 Useful Commands:" -ForegroundColor $Blue
Write-Host "==================" -ForegroundColor $Blue
Write-Host "Switch context: kubectl config use-context kind-$ClusterName" -ForegroundColor $Yellow
Write-Host "View all pods: kubectl get pods -A" -ForegroundColor $Yellow
Write-Host "Delete cluster: kind delete cluster --name $ClusterName" -ForegroundColor $Yellow

Write-Success "Kubernetes cluster setup complete! 🎉"
Write-Host "`nNext steps:" -ForegroundColor $Blue
Write-Host "1. Verify all components are running" -ForegroundColor $White
Write-Host "2. Proceed to Task 1.1.2: Configure namespace and RBAC" -ForegroundColor $White
Write-Host "3. Start deploying data platform components" -ForegroundColor $White
