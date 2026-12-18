#!/bin/bash
# stats.sh : analyse la fréquentation du site à partir du journal du conteneur
# Usage : ./scripts/stats.sh [nom_du_conteneur]   (par défaut : site)

# Nom du conteneur : premier argument, ou "site" s'il n'y en a pas
CONTENEUR="${1:-site}"

# Vérifie que le conteneur existe (docker inspect échoue sinon)
if ! docker inspect "$CONTENEUR" > /dev/null 2>&1; then
    # Message clair sur la sortie d'erreur
    echo "Erreur : le conteneur '$CONTENEUR' n'existe pas. Lancez d'abord ./scripts/deploy.sh" >&2
    # Arrêt avec un code d'échec
    exit 1
fi

# Lit le journal (2>/dev/null écarte les messages de démarrage d'Apache) et garde les requêtes HTTP
LOGS=$(docker logs "$CONTENEUR" 2>/dev/null | grep 'HTTP/')

# Si aucune ligne de requête n'a été trouvée, le site n'a reçu aucune visite
if [ -z "$LOGS" ]; then
    # Message clair sur la sortie d'erreur
    echo "Aucune visite enregistrée pour le conteneur '$CONTENEUR'." >&2
    # Arrêt avec un code d'échec
    exit 1
fi

# Nombre de requêtes : une ligne du journal = une requête
REQUETES=$(printf '%s\n' "$LOGS" | wc -l)
# Erreurs 404 : le champ 9 (séparateur espace) est le code de réponse
ERREURS_404=$(printf '%s\n' "$LOGS" | cut -d' ' -f9 | grep -c '^404$')

# Affiche le nombre de requêtes
echo "Requêtes : $REQUETES"
# Affiche le nombre d'erreurs 404
echo "Erreurs 404 : $ERREURS_404"
