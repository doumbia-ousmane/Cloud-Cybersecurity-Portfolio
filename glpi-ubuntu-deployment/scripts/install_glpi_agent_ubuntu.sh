#!/usr/bin/env bash
# Script d'installation et configuration de GLPI-Agent 1.21 (Snap) sur client Ubuntu
set -euo pipefail

GLPI_SERVER_URL="${1:-http://192.168.139.133/}"
SNAP_FILE="${2:-glpi-agent_1.21_amd64.snap}"

echo "[1/4] Installation du paquet Snap ${SNAP_FILE}..."
sudo snap install --classic --dangerous "${SNAP_FILE}"

echo "[2/4] Configuration du serveur GLPI cible (${GLPI_SERVER_URL})..."
sudo snap set glpi-agent "server=${GLPI_SERVER_URL}"

echo "[3/4] Démarrage du service et envoi immédiat de l'inventaire..."
sudo snap start --enable glpi-agent
sudo glpi-agent --force

echo "[4/4] Vérification de l'état du service..."
snap services glpi-agent
echo "Inventaire client Ubuntu envoyé vers ${GLPI_SERVER_URL}."
