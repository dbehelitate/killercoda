# 🎈 Welcome to the AI Preschool Playground!

```
export GWAPI_VERSION=1.7.0
kubectl apply --server-side \
  -f "https://github.com/kubernetes-sigs/gateway-api/releases/download/v${GWAPI_VERSION}/experimental-install.yaml"

```

```
helm upgrade -i --create-namespace \
  --namespace agentgateway-system \
  --version v1.8.1 \
  agentgateway-crds \
  oci://cr.agentgateway.dev/charts/agentgateway-crds
```

```
helm upgrade -i \
  --namespace agentgateway-system \
  agentgateway \
  oci://cr.agentgateway.dev/charts/agentgateway \
  --version v1.8.1 \
  --wait
```

```
kubectl config set-context --current \
  --namespace=agentgateway-system
```
