#!/usr/bin/env bash

CYAN=$'\033[1;36m'
GREEN=$'\033[1;32m'
GRAY=$'\033[0;90m'
RESET=$'\033[0m'

while [ ! -f /tmp/background_ready ]; do sleep 0.1; done

clear



# Display SYSTEM ONE initialization and Helm output
echo -e "\e[1;36m"
cat /tmp/background.log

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
# Display scenario banner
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


printf '%b' "$CYAN"
cat <<'EOF'
      $$\ $$\                 $$\                 $$\ $$\   $$\                $$\
      $$ |$$ |                $$ |                $$ |\__|  $$ |               $$ |
 $$$$$$$ |$$$$$$$\   $$$$$$\  $$$$$$$\   $$$$$$\  $$ |$$\ $$$$$$\    $$$$$$\ $$$$$$\    $$$$$$\
$$  __$$ |$$  __$$\ $$  __$$\ $$  __$$\ $$  __$$\ $$ |$$ |\_$$  _|   \____$$\\_$$  _|  $$  __$$\
$$ /  $$ |$$ |  $$ |$$$$$$$$ |$$ |  $$ |$$$$$$$$ |$$ |$$ |  $$ |     $$$$$$$ | $$ |    $$$$$$$$ |
$$ |  $$ |$$ |  $$ |$$  ____| $$ |  $$ |$$  ____| $$ |$$ |  $$ |$$\ $$  __ $$ |$$ |$$\ $$  ____|
\$$$$$$$ |$$$$$$$  |\$$$$$$$\ $$ |  $$ |\$$$$$$$\ $$ |$$ |  \$$$$  |\$$$$$$$ | \$$$$  |\$$$$$$$\
 \_______|\_______/  \_______|\__|  \__| \_______|\__|\__|   \____/  \_______|  \____/  \_______|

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

EOF


