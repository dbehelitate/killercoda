#!/usr/bin/env bash
set -Eeuo pipefail

# ============================================================
# RESET HANDSHAKE FILES
# ============================================================
rm -f \
  /tmp/system_one_banner.txt \
  /tmp/system_one_banner.txt.tmp \
  /tmp/banner.txt \
  /tmp/banner.txt.tmp \
  /tmp/background_ready

# Keep background setup output out of the foreground terminal.
exec > /tmp/background.log 2>&1

# ============================================================
# SYSTEM ONE | MAKE THE FIRST BANNER AVAILABLE TO foreground.sh
# foreground.sh prints this file before running the Helm installs.
# ============================================================
cat <<'SYSTEM_ONE_EOF' > /tmp/system_one_banner.txt.tmp
╔══════════════════════════════════════════════════════════════╗
║                                                              ║
║  ███████╗██╗   ██╗███████╗████████╗███████╗███╗   ███╗       ║
║  ██╔════╝╚██╗ ██╔╝██╔════╝╚══██╔══╝██╔════╝████╗ ████║       ║
║  ███████╗ ╚████╔╝ ███████╗   ██║   █████╗  ██╔████╔██║       ║
║  ╚════██║  ╚██╔╝  ╚════██║   ██║   ██╔══╝  ██║╚██╔╝██║       ║
║  ███████║   ██║   ███████║   ██║   ███████╗██║ ╚═╝ ██║       ║
║  ╚══════╝   ╚═╝  ╚══════╝   ╚═╝   ╚══════╝╚═╝     ╚═╝        ║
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
SYSTEM_ONE_EOF
mv /tmp/system_one_banner.txt.tmp /tmp/system_one_banner.txt

# ============================================================
# CREATE THE ORIGINAL SCENARIO BANNER
# foreground.sh displays this only after all Helm installs finish.
# ============================================================
cat <<'SCENARIO_EOF' > /tmp/banner.txt.tmp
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

SCENARIO_EOF
mv /tmp/banner.txt.tmp /tmp/banner.txt

# Signal foreground.sh that both banner files are ready.
touch /tmp/background_ready

printf 'Banner files prepared for foreground.sh.\n'
