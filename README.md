# Projet-final

Projet final du module Linux & environnement de développement IA (Team Crouton).

Un site web statique (dossier `site/`) livré dans une image Docker basée sur `php:8.4-apache`,
déployé sur un serveur Linux (Ubuntu dans WSL ou Multipass) avec deux scripts bash :
`scripts/deploy.sh` pour le mettre à jour et `scripts/stats.sh` pour analyser sa fréquentation.

## Structure du dépôt

```
projet-final/
├── Dockerfile               # image du site (php:8.4-apache + site/)
├── .dockerignore            # fichiers exclus du build (.git, scripts…)
├── .gitattributes           # force les fins de ligne LF pour les scripts
├── .github/workflows/
│   └── docker.yml           # construit l'image à chaque pull request
├── README.md
├── scripts/
│   ├── deploy.sh            # met à jour et redéploie le site
│   └── stats.sh             # statistiques de fréquentation
└── site/
    ├── index.html
    ├── style.css
    └── images/
```

## Installation sur un serveur neuf

Prérequis : Ubuntu (WSL ou Multipass) avec `git`, `curl` et Docker installés et lancés.

### 1. Cloner le dépôt

```bash
mkdir -p ~/serveur
cd ~/serveur
git clone https://github.com/Team-Crouton/Projet-final.git projet-final
cd projet-final
ls -l scripts/        # les deux scripts doivent afficher -rwxr-xr-x
```

Les droits d'exécution sont enregistrés dans Git (`git update-index --chmod=+x scripts/*.sh`) :
aucun `chmod` n'est nécessaire après le clone.

### 2. Domaine local

```bash
echo "127.0.0.1 crouton.test" | sudo tee -a /etc/hosts
```

### 3. Premier déploiement

```bash
docker rm -f site     # libère le port 8081 si un ancien conteneur "site" existe (TP 3)
./scripts/deploy.sh
curl http://crouton.test:8081
```

Le premier `docker build` télécharge l'image `php:8.4-apache` : il prend quelques minutes.
