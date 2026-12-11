#!/usr/bin/env bash
set -e

CYAN=$'\033[1;36m'
GREEN=$'\033[1;32m'
GRAY=$'\033[0;90m'
RESET=$'\033[0m'

# ============================================================
# SYSTEM ONE | KUBERNETES AGENTGATEWAY DEPLOYMENT
# ============================================================

printf '%b' "$CYAN"
cat <<'EOF'
╔══════════════════════════════════════════════════════════════╗
║                                                              ║
║  ███████╗██╗   ██╗███████╗████████╗███████╗███╗   ███╗      ║
║  ██╔════╝╚██╗ ██╔╝██╔════╝╚══██╔══╝██╔════╝████╗ ████║      ║
║  ███████╗ ╚████╔╝ ███████╗   ██║   █████╗  ██╔████╔██║      ║
║  ╚════██║  ╚██╔╝  ╚════██║   ██║   ██╔══╝  ██║╚██╔╝██║      ║
║  ███████║   ██║   ███████║   ██║   ███████╗██║ ╚═╝ ██║      ║
║  ╚══════╝   ╚═╝   ╚══════╝   ╚═╝   ╚══════╝╚═╝     ╚═╝      ║
║                                                              ║
║   ██████╗ ███╗   ██╗███████╗                                 ║
║  ██╔═══██╗████╗  ██║██╔════╝                                 ║
║  ██║   ██║██╔██╗ ██║█████╗                                   ║
║  ██║   ██║██║╚██╗██║██╔══╝                                   ║
║  ╚██████╔╝██║ ╚████║███████╗                                 ║
║   ╚═════╝ ╚═╝  ╚═══╝╚══════╝                                 ║
║                                                              ║
║              KUBERNETES AGENTGATEWAY DEPLOYMENT              ║
║                      SYSTEM INITIALIZATION                  ║
║                                                              ║
╚══════════════════════════════════════════════════════════════╝
EOF
printf '%b\n' "$RESET"

# ============================================================
# STEP 01 | INSTALL KUBERNETES GATEWAY API
# ============================================================

export GWAPI_VERSION=1.7.0

kubectl apply --server-side \
  -f "https://github.com/kubernetes-sigs/gateway-api/releases/download/v${GWAPI_VERSION}/standard-install.yaml"

printf '%b\n' "${CYAN}[${GREEN}#####${GRAY}...............${CYAN}]${RESET}"

# ============================================================
# STEP 02 | INSTALL AGENTGATEWAY CRDs
# ============================================================

helm upgrade -i --create-namespace \
  --namespace agentgateway-system \
  --version v1.8.1 \
  agentgateway-crds \
  oci://cr.agentgateway.dev/charts/agentgateway-crds

printf '%b\n' "${CYAN}[${GREEN}##########${GRAY}..........${CYAN}]${RESET}"

# ============================================================
# STEP 03 | INSTALL AGENTGATEWAY CONTROL PLANE
# ============================================================

helm upgrade -i \
  --namespace agentgateway-system \
  agentgateway \
  oci://cr.agentgateway.dev/charts/agentgateway \
  --version v1.8.1 \
  --wait

printf '%b\n' "${CYAN}[${GREEN}###############${GRAY}.....${CYAN}]${RESET}"

# ============================================================
# STEP 04 | CONFIGURE DEFAULT KUBERNETES NAMESPACE
# ============================================================

kubectl config set-context --current \
  --namespace=agentgateway-system

printf '%b\n' "${CYAN}[${GREEN}####################${CYAN}]${RESET}"

# ============================================================
# SYSTEM ONE | DEPLOYMENT COMPLETE
# ============================================================

printf '\n%b' "$GREEN"
echo "  SYSTEM ONE INITIALIZATION COMPLETE"
echo "  AGENTGATEWAY DEPLOYMENT SEQUENCE FINISHED"
printf '%b\n\n' "$RESET"

while [ ! -f /tmp/banner.txt ]; do sleep 0.1; done; clear; echo -e "\e[1;32m"; cat /tmp/banner.txt; echo -e "\n⚡Env Ready⚡\e[0m\n"
