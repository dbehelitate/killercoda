#!/bin/bash
#Custom Decision Model Deployment

#First i download the kubernetes gateway api extension
export GWAPI_VERSION=1.7.0
kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v$GWAPI_VERSION/standard-install.yaml

#the the ag crd
helm upgrade -i --create-namespace \
  --namespace agentgateway-system \
  --version 0.0.0-latest-dev agentgateway-crds oci://cr.agentgateway.dev/charts/agentgateway-crds

#and ag ControlPlane
helm upgrade -i -n agentgateway-system agentgateway oci://cr.agentgateway.dev/charts/agentgateway \
  --version 0.0.0-latest-dev \
  --set controller.image.pullPolicy=Always






########################################
#Jev TypeSafe Deployment
#kubectl apply -f https://raw.githubusercontent.com/agentgateway/agentgateway/main/manifests/crds.yaml

# Apply local manifests
#kubectl apply -f manifests/jev-webhook-deployment.yaml
#kubectl apply -f manifests/mock-llm-deployment.yaml
#kubectl apply -f manifests/gateway-config.yaml

# Wait for deployments to be ready
#kubectl wait --for=condition=available --timeout=60s deployment/jev-webhook
#kubectl wait --for=condition=available --timeout=60s deployment/mock-llm
#kubectl wait --for=condition=available --timeout=120s deployment/agentgateway

# Signal readiness to foreground.sh
touch /tmp/background_ready
