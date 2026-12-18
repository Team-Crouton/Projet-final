# Projet final : Team Crouton

Projet final du module Linux & environnement de développement IA (Team Crouton).

Un site web statique (dossier `site/`) livré dans une image Docker basée sur `php:8.4-apache`,
déployé sur un serveur Linux (Ubuntu dans WSL ou Multipass) avec deux scripts bash :
`scripts/deploy.sh` pour le mettre à jour et `scripts/stats.sh` pour analyser sa fréquentation.

## Sommaire

- [Structure du dépôt](#structure-du-dépôt)
- [Installation sur un serveur neuf](#installation-sur-un-serveur-neuf)
- [Les scripts](#les-scripts)
- [Captures](#captures)
- [Qui a fait quoi](#qui-a-fait-quoi)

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

## Les scripts

### `scripts/deploy.sh` : mise à jour en une commande

1. se place à la racine du dépôt (d'où qu'il soit lancé) et fait `git pull` ;
2. reconstruit l'image `projet-final` et remplace le conteneur `site` sur le port 8081 ;
3. vérifie avec `curl` que le site répond : affiche « Déploiement réussi », sinon un message d'échec et `exit 1`.

Bonus, une commande `deployer` utilisable depuis n'importe quel dossier :

```bash
echo "alias deployer='~/serveur/projet-final/scripts/deploy.sh'" >> ~/.bashrc
source ~/.bashrc
deployer
```

### `scripts/stats.sh` : fréquentation du site

Lit le journal Apache du conteneur (`docker logs site 2>/dev/null`) et affiche, avec des pipes
(`grep`, `cut`, `sort`, `uniq -c`, `sort -rn`, `head`) :

```
Requêtes : 7
Erreurs 404 : 2
IP la plus active : 172.17.0.1
Page la plus demandée : /
```

S'arrête avec un message clair et `exit 1` si le conteneur n'existe pas ou n'a reçu aucune visite.
Bonus : le nom du conteneur peut être passé en argument (`./scripts/stats.sh autre-conteneur`), `site` par défaut.

## Intégration continue

Le workflow `.github/workflows/docker.yml` construit l'image à chaque pull request.
Le check `build` est obligatoire dans le ruleset de `main` : une PR qui casse le `Dockerfile` ne peut pas être fusionnée.

## Commandes utiles

```bash
docker ps                 # conteneurs en cours d'exécution
docker logs site          # journal Apache du conteneur site
docker images             # images présentes sur le serveur
docker exec -it site bash # ouvrir un shell dans le conteneur
```

## Dépannage

- `cannot execute: required file not found` : le script a des fins de ligne CRLF (Windows).
  Le fichier `.gitattributes` force LF ; sinon, dans VS Code, passer en `LF` en bas à droite et recommiter.
- `port is already allocated` : un autre conteneur utilise le port 8081 (`docker ps`, puis `docker rm -f <nom>`).
- `Cannot connect to the Docker daemon` : Docker n'est pas lancé (`sudo service docker start`).

## Captures

`./scripts/deploy.sh` qui réussit :

![deploy.sh](captures/deploy.webp)

`./scripts/stats.sh` :

![stats.sh](captures/stats.png)

`curl http://crouton.test:8081` :

![curl](captures/curl.webp)

## Démonstration (soutenance)

```bash
git clone https://github.com/Team-Crouton/Projet-final.git projet-final
cd projet-final
ls -l scripts/
./scripts/deploy.sh
curl http://crouton.test:8081
./scripts/stats.sh
```

## Qui a fait quoi

| Membre (GitHub) | Issue | Livrable |
|---|---|---|
| @marcdylan2911-star | #1 Générer le site | `site/` |
| @snyska | #2 Écrire le Dockerfile | `Dockerfile`, `.dockerignore`, workflow |
| @adamkaraouni14-wq | #3 Écrire le script de déploiement | `scripts/deploy.sh` |
| @Adam7555 | #4 Écrire le script de statistiques | `scripts/stats.sh` |
| @marcdylan2911-star | #5 Rédiger le README | `README.md` |
