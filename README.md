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
