#!/usr/bin/env bash
# Builds the signed APT repository into the directory given as argument, from
# the .deb files of releases/ (downloaded from GitHub releases) and incoming/.
#
# Every version is kept: apt-ftparchive indexes every file of pool/, so a
# previous version stays installable with `apt install <package>=<version>`.
#
# SIGNING_KEY is the fingerprint of the GPG key that signs the repository; its
# passphrase must already be cached in gpg-agent.
set -euo pipefail

site="${1:?usage: build-repo.sh <output directory>}"
signing_key="${SIGNING_KEY:?SIGNING_KEY must hold the signing key fingerprint}"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
conf="${repo_root}/conf/apt-ftparchive.conf"
suite="stable"
component="main"
architectures="$(sed -n 's/^[[:space:]]*Architectures "\(.*\)";/\1/p' "${conf}")"

rm -rf "${site}"
mkdir -p "${site}/pool/${component}"
site="$(cd "${site}" && pwd)"

# Debian pool layout: pool/main/<initial>/<package>/, with lib<x> packages
# grouped under their first four letters.
shopt -s nullglob
for deb in "${repo_root}"/releases/*.deb "${repo_root}"/incoming/*.deb; do
    name="$(basename "${deb}")"
    package="${name%%_*}"
    case "${package}" in
        lib?*) prefix="${package:0:4}" ;;
        *) prefix="${package:0:1}" ;;
    esac
    mkdir -p "${site}/pool/${component}/${prefix}/${package}"
    cp "${deb}" "${site}/pool/${component}/${prefix}/${package}/"
done

cd "${site}"
for architecture in ${architectures}; do
    index_dir="dists/${suite}/${component}/binary-${architecture}"
    mkdir -p "${index_dir}"
    apt-ftparchive --arch "${architecture}" packages "pool/${component}" > "${index_dir}/Packages"
    gzip -9 -n -k "${index_dir}/Packages"
    echo "${architecture}: $(grep -c '^Package:' "${index_dir}/Packages" || true) package version(s)"
done

# Written outside dists/ first, so the Release file does not index itself.
apt-ftparchive -c "${conf}" release "dists/${suite}" > Release.tmp
mv Release.tmp "dists/${suite}/Release"
gpg --batch --yes --local-user "${signing_key}" --clearsign \
    --output "dists/${suite}/InRelease" "dists/${suite}/Release"
gpg --batch --yes --local-user "${signing_key}" --armor --detach-sign \
    --output "dists/${suite}/Release.gpg" "dists/${suite}/Release"
gpg --export --armor "${signing_key}" > pubkey.gpg
