# Image officielle avec le serveur web Apache et PHP 8.4 (sert aussi un site en HTML seul)
FROM php:8.4-apache

# Copie uniquement le dossier site/ dans le dossier publié par Apache
COPY site/ /var/www/html/

# Documente le port sur lequel Apache écoute dans le conteneur
EXPOSE 80
