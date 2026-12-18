#!/bin/bash
# deploy.sh : met à jour le site et le redéploie dans Docker en une seule commande
# Usage : ./scripts/deploy.sh   (depuis n'importe quel dossier)

# Arrête le script dès qu'une commande échoue
set -e

# Nom de l'image Docker à construire
IMAGE="projet-final"
# Nom du conteneur qui fait tourner le site
CONTENEUR="site"
# Port de la machine qui redirige vers le port 80 du conteneur
PORT=8081

# Se place à la racine du dépôt : le dossier parent de scripts/ (readlink -f suit un éventuel lien)
cd "$(dirname "$(readlink -f "$0")")/.."
# Affiche le dossier dans lequel on travaille
echo "Dossier du dépôt : $(pwd)"
# Récupère les dernières modifications de la branche courante depuis GitHub
git pull

# Reconstruit l'image à partir du Dockerfile à la racine du dépôt
docker build -t "$IMAGE" .
# Supprime l'ancien conteneur s'il existe (|| true : pas d'erreur s'il n'existe pas encore)
docker rm -f "$CONTENEUR" 2>/dev/null || true
# Lance le nouveau conteneur en arrière-plan, port 8081 de la machine -> port 80 du conteneur
docker run -d --name "$CONTENEUR" -p "$PORT":80 "$IMAGE"

# Vérifie que le site répond : -s silencieux, -f échoue si erreur HTTP, -o jette la page,
# --retry réessaie 10 fois (1 s d'écart) sur toute erreur, le temps qu'Apache démarre
if curl -sf -o /dev/null --retry 10 --retry-delay 1 --retry-all-errors "http://localhost:$PORT"; then
    # Le site répond : on l'annonce
    echo "Déploiement réussi : http://localhost:$PORT"
else
    # Le site ne répond pas : message d'échec sur la sortie d'erreur
    echo "Échec du déploiement : le site ne répond pas sur le port $PORT" >&2
    # Code de sortie 1 pour signaler l'échec
    exit 1
fi
