# f4fez-apt-repo

Dépôt APT public pour mes paquets Debian/Ubuntu (`amd64`, `arm64`), construit
avec [reprepro](https://mirrorer.alioth.debian.org/) et publié automatiquement
sur GitHub Pages via GitHub Actions à chaque push sur `main`.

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

1. Déposer le fichier `.deb` dans `incoming/`.
2. Commit + push sur `main`.
3. Le workflow GitHub Actions (`.github/workflows/publish.yml`) reconstruit le
   dépôt avec `reprepro` et republie `dists/`, `pool/` et la clé publique sur
   GitHub Pages.

Le dossier `incoming/` contient l'ensemble des `.deb` publiés : le workflow
repart de zéro à chaque run et réinclut tous les fichiers présents.

## Structure

- `conf/distributions`, `conf/options` — configuration `reprepro` (suite unique
  `stable`, composant `main`, architectures `amd64`/`arm64`).
- `incoming/` — paquets `.deb` sources, committés dans le dépôt.
- `.github/workflows/publish.yml` — build + publication sur GitHub Pages.

`pool/`, `dists/`, `db/`, `lists/` sont générés par `reprepro` en CI et ne sont
jamais committés (voir `.gitignore`).

## Signature

Le dépôt est signé avec une clé GPG dédiée :

- Identité : `Florian MAZEN <76635263+f4fez@users.noreply.github.com>`
- Fingerprint : `D68497C46BD339F9E21370F162D86CF2BB91C73C`

La clé privée est stockée uniquement comme secret GitHub Actions
(`GPG_PRIVATE_KEY`, `GPG_PASSPHRASE`) et n'est jamais commitée dans ce dépôt.
