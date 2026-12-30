# shellcheck shell=sh
# Sourced by ci/build.sh: puts Hugo on the PATH. It is the extended release from github.com/gohugoio/hugo, fetched by
# version and checked against the release's checksum, into a directory of this run's own (hugo_dir, which the caller
# removes). The hugomods/hugo image the check ran in stopped at Hugo 0.165.0 (its last tag is from 2026-08), so the
# check runs in a pinned Node image (Debian, which has curl) and brings its own Hugo.
#
# Renovate follows the version (the comment above it), not the checksums: when it moves Hugo, copy the sha256 of the
# release's two linux archives (hugo_<version>_checksums.txt on the release's page) into the two lines below by hand.
#
# 0.169.0 is the last Hugo this theme builds with: its styles are compiled by libsass (layouts/partials/head.html,
# as upstream has it), which Hugo 0.170.0 removed, and renovate.json holds Hugo below 0.170 for that reason.

# renovate: datasource=github-releases depName=gohugoio/hugo
HUGO_VERSION=v0.169.0
HUGO_SHA256_AMD64=c41672a0725d307758a132bc94a962e59760eb33f9ba08c991b81f9881d6fa7d
HUGO_SHA256_ARM64=5b190e5d2836c09efe25cc6249f70bde8a6c5331ef412a4c9137e9d5de89a515

case $(uname -m) in
  x86_64) hugo_arch=amd64 hugo_sha256=$HUGO_SHA256_AMD64 ;;
  aarch64 | arm64) hugo_arch=arm64 hugo_sha256=$HUGO_SHA256_ARM64 ;;
  *) echo "ci/hugo.sh: no pinned Hugo build for $(uname -m)" >&2; exit 1 ;;
esac

hugo_dir=$(mktemp -d)
curl --fail --silent --show-error --location --retry 3 -o "$hugo_dir/hugo.tar.gz" \
  "https://github.com/gohugoio/hugo/releases/download/$HUGO_VERSION/hugo_extended_${HUGO_VERSION#v}_linux-$hugo_arch.tar.gz"
echo "$hugo_sha256  $hugo_dir/hugo.tar.gz" | sha256sum --check --strict - >/dev/null
tar -xzf "$hugo_dir/hugo.tar.gz" -C "$hugo_dir" hugo
rm "$hugo_dir/hugo.tar.gz"
PATH=$hugo_dir:$PATH
export PATH
