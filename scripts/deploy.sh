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
