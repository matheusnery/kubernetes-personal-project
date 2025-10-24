# 🛠️ DataPlatform - Comandos Úteis

## 🚀 Quick Start
```powershell
# Setup completo do cluster
.\scripts\setup-k8s.ps1

# Verificar status
kubectl get nodes
kubectl get pods -A
```

## 🎯 Kubernetes Básico

### Cluster Management
```powershell
# Criar cluster
kind create cluster --config k8s/kind-config.yaml --name dataplatform

# Deletar cluster  
kind delete cluster --name dataplatform

# Listar clusters
kind get clusters

# Configurar context
kubectl config use-context kind-dataplatform
```

### Nodes & Pods
```powershell
# Ver nodes
kubectl get nodes -o wide

# Ver todos os pods
kubectl get pods -A

# Ver pods específicos
kubectl get pods -n namespace-name

# Logs de um pod
kubectl logs pod-name -n namespace-name

# Descrever um pod
kubectl describe pod pod-name -n namespace-name
```

### Services & Ingress
```powershell
# Ver services
kubectl get svc -A

# Ver ingress
kubectl get ingress -A

# Port-forward para debug
kubectl port-forward svc/service-name 8080:80
```

## 🗂️ Namespaces

### Criar Namespaces
```powershell
# Namespace para data platform
kubectl create namespace dataplatform

# Namespace para monitoring
kubectl create namespace monitoring

# Namespace para kafka
kubectl create namespace kafka
```

### Trabalhar com Namespaces
```powershell
# Set default namespace
kubectl config set-context --current --namespace=dataplatform

# Ver recursos em namespace específico
kubectl get all -n dataplatform
```

## 💾 Storage

### Persistent Volumes
```powershell
# Ver PVs
kubectl get pv

# Ver PVCs
kubectl get pvc -A

# Criar PVC
kubectl apply -f k8s/storage/pvc.yaml
```

## 🔒 Secrets & ConfigMaps

### Secrets
```powershell
# Criar secret genérico
kubectl create secret generic my-secret --from-literal=key1=value1

# Criar secret para registry
kubectl create secret docker-registry my-registry-secret \
  --docker-server=my-registry.com \
  --docker-username=user \
  --docker-password=pass
```

### ConfigMaps
```powershell
# Criar configmap
kubectl create configmap my-config --from-file=config.properties

# Ver configmaps
kubectl get configmaps -A
```

## 🐳 Docker & Registry

### Build & Push
```powershell
# Build image
docker build -t my-app:latest .

# Tag for local registry
docker tag my-app:latest localhost:5000/my-app:latest

# Push to registry
docker push localhost:5000/my-app:latest
```

### Local Registry
```powershell
# Start local registry
docker run -d -p 5000:5000 --name registry registry:2

# Connect to kind cluster
kubectl apply -f k8s/registry/local-registry.yaml
```

## 📊 Monitoring & Debug

### Resource Usage
```powershell
# Top nodes
kubectl top nodes

# Top pods
kubectl top pods -A

# Describe resource usage
kubectl describe node node-name
```

### Events & Logs
```powershell
# Ver events
kubectl get events --sort-by='.lastTimestamp'

# Logs de container específico
kubectl logs pod-name -c container-name

# Logs em tempo real
kubectl logs -f pod-name
```

### Debug Pods
```powershell
# Entrar em pod
kubectl exec -it pod-name -- /bin/bash

# Executar comando em pod
kubectl exec pod-name -- command

# Copy files
kubectl cp local-file pod-name:/path/to/file
```

## 🌐 Networking

### Port Forwarding
```powershell
# Forward para service
kubectl port-forward svc/my-service 8080:80

# Forward para pod
kubectl port-forward pod/my-pod 8080:80

# Forward para deployment
kubectl port-forward deployment/my-deployment 8080:80
```

### Testing Connectivity
```powershell
# Test DNS resolution
kubectl run test-pod --image=busybox --rm -it -- nslookup my-service

# Test connectivity
kubectl run test-pod --image=curlimages/curl --rm -it -- curl http://my-service
```

## 🔧 Troubleshooting

### Common Issues
```powershell
# Pod not starting
kubectl describe pod pod-name
kubectl logs pod-name

# Service not accessible
kubectl get endpoints service-name
kubectl describe svc service-name

# Ingress not working
kubectl describe ingress ingress-name
kubectl get svc -n ingress-nginx
```

### Cleanup
```powershell
# Delete all pods in namespace
kubectl delete pods --all -n namespace-name

# Delete all resources in namespace
kubectl delete all --all -n namespace-name

# Force delete stuck pod
kubectl delete pod pod-name --force --grace-period=0
```

## 📦 Package Management

### Helm (se usado)
```powershell
# Add repository
helm repo add bitnami https://charts.bitnami.com/bitnami

# Update repositories
helm repo update

# Install chart
helm install my-release bitnami/kafka

# List releases
helm list

# Uninstall release
helm uninstall my-release
```

## 🔄 CI/CD Commands

### GitOps Style
```powershell
# Apply all configurations
kubectl apply -f k8s/ -R

# Apply specific folder
kubectl apply -f k8s/kafka/

# Dry run
kubectl apply -f k8s/app.yaml --dry-run=client -o yaml
```

### Rolling Updates
```powershell
# Update deployment
kubectl set image deployment/my-app container=my-app:new-version

# Check rollout status
kubectl rollout status deployment/my-app

# Rollback
kubectl rollout undo deployment/my-app
```

## 🎯 Specific to Our DataPlatform

### Kafka
```powershell
# Check Kafka pods
kubectl get pods -n kafka

# Kafka logs
kubectl logs -f kafka-0 -n kafka

# Connect to Kafka
kubectl exec -it kafka-0 -n kafka -- /bin/bash
```

### Spark
```powershell
# List Spark applications
kubectl get sparkapplications

# Spark driver logs
kubectl logs spark-driver-pod

# Spark UI port-forward
kubectl port-forward svc/spark-ui 4040:4040
```

### MinIO
```powershell
# MinIO console
kubectl port-forward svc/minio-console 9090:9090

# MinIO API
kubectl port-forward svc/minio-api 9000:9000
```

### Superset
```powershell
# Superset UI
kubectl port-forward svc/superset 8088:8088

# Superset logs
kubectl logs -f deployment/superset
```

---

## 📚 Useful Aliases

Add to your PowerShell profile:
```powershell
# Kubernetes aliases
Set-Alias k kubectl
function kgp { kubectl get pods $args }
function kgs { kubectl get svc $args }
function kgn { kubectl get nodes $args }
function kdp { kubectl describe pod $args }
function kl { kubectl logs $args }
```

---

**Tip**: Keep this file handy during development! 🚀
