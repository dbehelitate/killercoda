#!/usr/bin/env bash

# Preserve caller-provided colors, with ANSI defaults when run standalone.
CYAN="${CYAN:-$'\033[1;36m'}"
GREEN="${GREEN:-$'\033[1;32m'}"
GRAY="${GRAY:-$'\033[1;90m'}"
RESET="${RESET:-$'\033[0m'}"

# ============================================================
# FIRST | PRINT THE SYSTEM ONE BANNER CREATED BY background.sh
# ============================================================
SYSTEM_ONE_BANNER_FILE=/tmp/system_one_banner.txt

while [[ ! -s "$SYSTEM_ONE_BANNER_FILE" ]]; do
  sleep 0.1
done

printf '%b' "$CYAN"
cat -- "$SYSTEM_ONE_BANNER_FILE"
printf '%b\n' "$RESET"

# ============================================================
# STEP 01 | INSTALL GATEWAY API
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
# STEP 03 | INSTALL AGENTGATEWAY
# ============================================================
helm upgrade -i \
  --namespace agentgateway-system \
  agentgateway \
  oci://cr.agentgateway.dev/charts/agentgateway \
  --version v1.8.1 \
  --wait

printf '%b\n' "${CYAN}[${GREEN}###############${GRAY}.....${CYAN}]${RESET}"

# ============================================================
# STEP 04 | SET DEFAULT NAMESPACE
# ============================================================
kubectl config set-context --current \
  --namespace=agentgateway-system

printf '%b\n' "${CYAN}[${GREEN}####################${CYAN}]${RESET}"

# ============================================================
# DEPLOYMENT COMPLETE
# ============================================================
printf '\n%b' "$GREEN"
echo "  SYSTEM ONE INITIALIZATION COMPLETE"
echo "  AGENTGATEWAY DEPLOYMENT SEQUENCE FINISHED"
printf '%b\n\n' "$RESET"

# ============================================================
# FINAL | DISPLAY THE ORIGINAL SCENARIO BANNER
# background.sh writes /tmp/banner.txt, then touches
# /tmp/background_ready. Display it only after Helm completes.
# ============================================================
while [[ ! -f /tmp/background_ready ]]; do
  sleep 0.1
done

printf '%b' "$GREEN"
cat -- /tmp/banner.txt
printf '%b\n' "$RESET"
printf '\n⚡Env Ready⚡\n\n'
