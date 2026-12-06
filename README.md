# f4fez-apt-repo

Dépôt APT public pour mes paquets Debian/Ubuntu (`amd64`, `arm64`), construit
avec `apt-ftparchive` et publié automatiquement sur GitHub Pages via GitHub
Actions. Toutes les versions publiées restent installables.

## Utilisation (côté client)

```sh
curl -fsSL https://f4fez.github.io/f4fez-apt-repo/pubkey.gpg \
  | sudo gpg --dearmor -o /usr/share/keyrings/f4fez-apt-repo.gpg

echo "deb [signed-by=/usr/share/keyrings/f4fez-apt-repo.gpg] https://f4fez.github.io/f4fez-apt-repo stable main" \
  | sudo tee /etc/apt/sources.list.d/f4fez-apt-repo.list

sudo apt update
```

Les paquets sont ensuite installables normalement :

```sh
sudo apt install <nom-du-paquet>
```

## Publier un nouveau paquet

### Depuis les releases GitHub (automatique)

Les dépôts listés dans `github-releases.txt` (un `owner/repo` par ligne) sont
suivis : à chaque construction, le workflow télécharge les `.deb` de **toutes**
leurs releases publiées (ni brouillon, ni préversion) et vérifie leur SHA-256
avec l'empreinte enregistrée par GitHub.

La construction est déclenchée :

- par la release elle-même : le workflow du projet envoie un
  `repository_dispatch` de type `package-released` (il lui faut un jeton
  autorisé à écrire sur ce dépôt, voir ci-dessous) ;
- chaque jour par un cron, en filet de sécurité ;
- à chaque push sur `main`, ou à la main (`workflow_dispatch`).

Pour suivre un nouveau projet, ajouter son `owner/repo` à `github-releases.txt`.
Côté projet, le jeton est un fine-grained PAT du compte `f4fez` limité à ce
dépôt, avec la permission *Contents: Read and write*, stocké comme secret
`APT_REPO_DISPATCH_TOKEN`.

### Ajout manuel

1. Déposer le fichier `.deb` dans `incoming/`.
2. Commit + push sur `main`.

### Avant publication

Un job installe tous les paquets du dépôt fraîchement construit dans un
conteneur `debian:bookworm` (amd64 et arm64) et vérifie que leurs binaires
trouvent toutes leurs bibliothèques. GitHub Pages n'est mis à jour que si ce
test passe.

Une version précédente s'installe avec `sudo apt install <paquet>=<version>`
(liste des versions : `apt-cache madison <paquet>`).

## Structure

- `conf/apt-ftparchive.conf` — champs du fichier `Release` (suite unique
  `stable`, composant `main`, architectures `amd64`/`arm64`).
- `scripts/build-repo.sh` — construit et signe le dépôt (`pool/`, `dists/`,
  `pubkey.gpg`) ; utilisable en local.
- `github-releases.txt` — projets dont les releases sont publiées.
- `incoming/` — paquets `.deb` ajoutés à la main, committés dans le dépôt.
- `.github/workflows/publish.yml` — téléchargement, construction, test
  d'installation et publication sur GitHub Pages.

`pool/`, `dists/` et `releases/` sont générés en CI et ne sont jamais committés.

## Signature

Le dépôt est signé avec une clé GPG dédiée :

- Identité : `Florian MAZEN <76635263+f4fez@users.noreply.github.com>`
- Fingerprint : `D68497C46BD339F9E21370F162D86CF2BB91C73C`

La clé privée est stockée uniquement comme secret GitHub Actions
(`GPG_PRIVATE_KEY`, `GPG_PASSPHRASE`) et n'est jamais commitée dans ce dépôt.
