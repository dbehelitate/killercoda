#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# TERMINAL COLORS
# ============================================================

# Use ANSI colours when stdout is a terminal.
if [[ -t 1 ]]; then
  CYAN=$'\033[1;36m'
  GREEN=$'\033[1;32m'
  GRAY=$'\033[0;37m'
  RESET=$'\033[0m'
else
  CYAN=''
  GREEN=''
  GRAY=''
  RESET=''
fi

# ============================================================
# SYSTEM ONE | INITIALIZATION
# ============================================================

printf '%b' "$CYAN"
cat <<'BANNER'
╔══════════════════════════════════════════════════════════════╗
║                                                              ║
║  ███████╗██╗   ██╗███████╗████████╗███████╗███╗   ███╗       ║
║  ██╔════╝╚██╗ ██╔╝██╔════╝╚══██╔══╝██╔════╝████╗ ████║       ║
║  ███████╗ ╚████╔╝ ███████╗   ██║   █████╗  ██╔████╔██║       ║
║  ╚════██║  ╚██╔╝  ╚════██║   ██║   ██╔══╝  ██║╚██╔╝██║       ║
║  ███████║   ██║   ███████║   ██║   ███████╗██║ ╚═╝ ██║       ║
║  ╚══════╝   ╚═╝   ╚══════╝   ╚═╝   ╚══════╝╚═╝     ╚═╝       ║
║                                                              ║
║   ██████╗ ███╗   ██╗███████╗                                 ║
║  ██╔═══██╗████╗  ██║██╔════╝                                 ║
║  ██║   ██║██╔██╗ ██║█████╗                                   ║
║  ██║   ██║██║╚██╗██║██╔══╝                                   ║
║  ╚██████╔╝██║ ╚████║███████╗                                 ║
║   ╚═════╝ ╚═╝  ╚═══╝╚══════╝                                 ║
║                                                              ║
║              KUBERNETES AGENTGATEWAY DEPLOYMENT              ║
║                      SYSTEM INITIALIZATION                   ║
║                                                              ║
╚══════════════════════════════════════════════════════════════╝
BANNER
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

kubectl config set-context --current --namespace=agentgateway-system

printf '%b\n' "${CYAN}[${GREEN}####################${CYAN}]${RESET}"

# ============================================================
# DEPLOYMENT COMPLETE
# ============================================================

printf '\n%b' "$GREEN"
echo "  SYSTEM ONE INITIALIZATION COMPLETE"
echo "  AGENTGATEWAY DEPLOYMENT SEQUENCE FINISHED"
printf '%b\n\n' "$RESET"

# ============================================================
# SCENARIO OBJECTIVES
# ============================================================

cat <<'OBJECTIVES'
      $$\ $$\\                 $$\                 $$\ $$\   $$\                $$\
      $$ |$$ |                $$ |                $$ |\__|  $$ |               $$ |
 $$$$$$$ |$$$$$$$\   $$$$$$\  $$$$$$$\   $$$$$$\  $$ |$$\ $$$$$$\    $$$$$$\ $$$$$$\    $$$$$$\
$$  __$$ |$$  __$$\ $$  __$$\ $$  __$$\ $$  __$$\ $$ |$$ |\_$$  _|   \____$$\\_$$  _|  $$  __$$\
$$ /  $$ |$$ |  $$ |$$$$$$$$ |$$ |  $$ |$$$$$$$$ |$$ |$$ |  $$ |     $$$$$$$ | $$ |    $$$$$$$$ |
$$ |  $$ |$$ |  $$ |$$  ____| $$ |  $$ |$$  ____| $$ |$$ |  $$ |$$\ $$  __ $$ |$$ |$$\ $$  ____|
\$$$$$$$ |$$$$$$$  |\$$$$$$$\ $$ |  $$ |\$$$$$$$\ $$ |$$ |  \$$$$  |\$$$$$$$ | \$$$$  |\$$$$$$$\
 \_______|\_______/  \_______|\_______| \_______|\__|\__|   \____/  \_______|  \____/  \_______|

==================================================
  🎯 SCENARIO OBJECTIVES
==================================================

  • agentgateway was installed in the foreground

  • Deploy Pod with 2 containers:

      - ollama
      - systemone model

  • implement agentgateway decision & system one api

  • let's test it with open ai sdk

  • let's build something NASTY using editor

==================================================
OBJECTIVES

printf '\n%b⚡Env Ready⚡%b\n' "$GREEN" "$RESET"
