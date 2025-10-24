# 📋 Task 1.1.1: Setup Cluster Kubernetes Local

## 🎯 Objetivo
Configurar um cluster Kubernetes local usando kind (Kubernetes in Docker) para desenvolvimento e testes da nossa plataforma de dados.

## 📚 Contexto
Como primeiro passo, precisamos de um ambiente Kubernetes funcional onde possamos deployar todos os componentes da nossa stack de dados. Vamos usar kind por ser leve, rápido e reproduzível.

## 🔧 Pré-requisitos
- Docker Desktop instalado e rodando
- Windows PowerShell ou WSL2
- Pelo menos 8GB RAM disponível
- 20GB espaço em disco

## ✅ Critérios de Aceite
1. Cluster kind criado com 3 nós (1 control-plane + 2 workers)
2. kubectl configurado e conectado ao cluster
3. Todos os nós em estado "Ready"
4. Ingress controller instalado e funcional
5. Teste de conectividade realizado com sucesso

## 📝 Especificações Técnicas

### Configuração do Cluster
- **Tipo**: kind (Kubernetes in Docker)
- **Nós**: 1 control-plane + 2 workers
- **Versão K8s**: 1.28+
- **CNI**: Flannel ou Calico
- **Ingress**: NGINX Ingress Controller

### Ports Expostos
- 80: HTTP Ingress
- 443: HTTPS Ingress
- 30000-32767: NodePort range

## 🚀 Passos de Implementação

### Passo 1: Instalar kind
```powershell
# Via Chocolatey (recomendado)
choco install kind

# Ou via download direto
# https://kind.sigs.k8s.io/docs/user/quick-start/#installation
```

### Passo 2: Criar configuração do cluster
Criar arquivo `k8s/kind-config.yaml` com:
- Configuração multi-node
- Port mappings para ingress
- Extra mounts para persistent volumes

### Passo 3: Criar o cluster
```powershell
kind create cluster --config k8s/kind-config.yaml --name dataplatform
```

### Passo 4: Verificar instalação
```powershell
kubectl cluster-info
kubectl get nodes
```

### Passo 5: Instalar Ingress Controller
```powershell
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
```

### Passo 6: Validar setup
```powershell
kubectl wait --namespace ingress-nginx --for=condition=ready pod --selector=app.kubernetes.io/component=controller --timeout=90s
```

## 📋 Checklist de Validação

- [ ] Docker Desktop rodando
- [ ] kind instalado (`kind version`)
- [ ] Arquivo `k8s/kind-config.yaml` criado
- [ ] Cluster criado com sucesso
- [ ] kubectl configurado (`kubectl config current-context`)
- [ ] 3 nós em estado Ready (`kubectl get nodes`)
- [ ] Ingress controller deployado
- [ ] Pods do ingress em estado Running
- [ ] Teste de conectividade com aplicação de exemplo

## 🧪 Testes de Validação

### Teste 1: Cluster Health
```powershell
kubectl get nodes -o wide
kubectl get pods -A
```

### Teste 2: Ingress Functionality
Deployar uma aplicação de teste e verificar acesso via ingress:
```powershell
kubectl create deployment hello-world --image=gcr.io/google-samples/hello-app:1.0
kubectl expose deployment hello-world --port=8080
```

### Teste 3: Storage
```powershell
kubectl get storageclass
```

## 🚨 Troubleshooting Comum

### Problema: Docker não está rodando
```
Solução: Iniciar Docker Desktop e aguardar startup completo
```

### Problema: Cluster não cria
```
Solução: 
1. Verificar se não há conflito de portas
2. Limpar clusters existentes: kind delete cluster --name dataplatform
3. Verificar logs: kind create cluster --verbosity=1
```

### Problema: Ingress não funciona
```
Solução:
1. Verificar se ingress controller está rodando
2. Aguardar alguns minutos para readiness
3. Verificar logs: kubectl logs -n ingress-nginx
```

## 📖 Recursos de Estudo

### Documentação Oficial
- [kind Quick Start](https://kind.sigs.k8s.io/docs/user/quick-start/)
- [Kubernetes Concepts](https://kubernetes.io/docs/concepts/)
- [NGINX Ingress Controller](https://kubernetes.github.io/ingress-nginx/)

### Vídeos Recomendados
- "Kubernetes in Docker (kind) Tutorial"
- "Understanding Kubernetes Networking"

### Artigos
- "Local Kubernetes Development with kind"
- "Kubernetes Ingress Explained"

## 🎯 Próximos Passos
Após completar esta task, você estará pronto para:
1. Task 1.1.2: Configurar namespace e RBAC
2. Começar a deployar os primeiros componentes
3. Explorar o cluster via kubectl

## 📞 Suporte
Se encontrar dificuldades:
1. Verifique os logs detalhados
2. Consulte a documentação oficial
3. Faça perguntas específicas sobre erros encontrados
4. Documente soluções encontradas para o time

---

**⏱️ Tempo estimado**: 2-3 horas
**🏷️ Complexidade**: Iniciante
**📅 Deadline**: End of Day 1

**Ready to start? Let's build this cluster! 🚀**
