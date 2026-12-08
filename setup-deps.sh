#!/bin/bash

set -e

BASE_DIR=$(cd `dirname $0` && pwd)
DOCS_DIR="$BASE_DIR/docs"
PUBLIC_DIR="$DOCS_DIR/.vuepress/public"
MERMAID_DIR="$PUBLIC_DIR/vendor"
BTCPAYSERVER_DIR="$BASE_DIR/deps/btcpayserver"
BTCPAYSERVER_REF="${BTCPAYSERVER_REF:-master}"
CONFIGURATOR_DIR="$BASE_DIR/deps/configurator"
if [[ -n "${BTCPAYSERVER_DOCKER_DIR:-}" ]]; then
  DOCKER_DIR=$(cd "$BTCPAYSERVER_DOCKER_DIR" && pwd)
else
  DOCKER_DIR="$BASE_DIR/deps/docker"
fi
VAULT_DIR="$BASE_DIR/deps/vault"
ZAPIER_DIR="$BASE_DIR/deps/zapier"
TOBSES_DIR="$BASE_DIR/deps/tobses"
NISABA_DIR="$BASE_DIR/deps/nisaba"
SMARTSTORE_DIR="$BASE_DIR/deps/smartstore"
DRUPAL_DIR="$BASE_DIR/deps/drupal"
GRANDNODE_DIR="$BASE_DIR/deps/grandnode"
BOLTCARDPLUGIN_DIR="$BASE_DIR/deps/boltcardplugin"
NOPCOMMERCE_DIR="$BASE_DIR/deps/nopcommerce"
XENFORO_DIR="$BASE_DIR/deps/xenforo"
ODOO_DIR="$BASE_DIR/deps/odoo"
WIX_DIR="$BASE_DIR/deps/wix"

mkdir -p "$MERMAID_DIR"
cp "$BASE_DIR/node_modules/mermaid/dist/mermaid.min.js" "$MERMAID_DIR/mermaid.min.js"
rm -rf "$DOCS_DIR/NBXplorer"

# Remove generated plugin guides now maintained in their source repositories.
rm -rf "$DOCS_DIR/Breez" "$DOCS_DIR/Bringin" "$DOCS_DIR/DynamicReports" \
  "$DOCS_DIR/LNDhubAPI" "$DOCS_DIR/Nostr" "$DOCS_DIR/VendorPay" \
  "$DOCS_DIR/PodServer" "$DOCS_DIR/SideShift" "$DOCS_DIR/TicketTailor" \
  "$DOCS_DIR/Trocador" "$DOCS_DIR/Wabisabi"

update_external() {
  file="$1"
  repo="$2"
  edit="$3"
  base="$4"
  explicit_path="$5"
  preserve_unicode="$6"
  if [[ -n "$explicit_path" ]]; then
    path="$explicit_path"
    folder=""
  else
    path="${file#${base}}"
    [[ $path = "Security.md" ]] && path="SECURITY.md"
    [[ $path = "README.md" || $path = "readme.md" || $path = "SECURITY.md" ]] && folder="" || folder="docs/"
  fi
  if [[ "$preserve_unicode" == "true" ]]; then
    content=$(cat "$file")
  else
    content=$(cat "$file" | tr -cd '\11\12\15\40-\176')
  fi
  # add frontmatter to omit edit links for external docs
  echo $'---\nexternalRepo: '"$repo"$'\neditLink: '"$edit/$folder$path"$'\n---\n'"$content" > "$file"
}

# BTCPay Server

echo "Setup dependency: BTCPayServer"

rm -rf "$DOCS_DIR/BTCPayServer" "$DOCS_DIR/Users" "$DOCS_DIR/Operators" "$DOCS_DIR/Developers"
mkdir -p "$DOCS_DIR/BTCPayServer" "$DOCS_DIR/Users" "$DOCS_DIR/Operators" "$DOCS_DIR/Developers"

if [ ! -d "$BTCPAYSERVER_DIR" ]; then
  git clone --branch "$BTCPAYSERVER_REF" https://github.com/btcpayserver/btcpayserver.git "$BTCPAYSERVER_DIR"
else
  cd "$BTCPAYSERVER_DIR" && git fetch origin "$BTCPAYSERVER_REF" && git checkout --detach FETCH_HEAD
fi

cd "$BTCPAYSERVER_DIR"

cp SECURITY.md "$DOCS_DIR/BTCPayServer/Security.md"
cp GLOSSARY.md "$DOCS_DIR/BTCPayServer/Glossary.md"
cp BTCPayServer.Tests/README.md "$DOCS_DIR/BTCPayServer/LocalDevSetup.md"
cp -r docs/users/. "$DOCS_DIR/Users"
cp -r docs/operators/. "$DOCS_DIR/Operators"
cp -r docs/developers/. "$DOCS_DIR/Developers"

update_external "$DOCS_DIR/BTCPayServer/Security.md" https://github.com/btcpayserver/btcpayserver https://github.com/btcpayserver/btcpayserver/edit/master "$DOCS_DIR"/BTCPayServer/
update_external "$DOCS_DIR/BTCPayServer/Glossary.md" https://github.com/btcpayserver/btcpayserver https://github.com/btcpayserver/btcpayserver/edit/master "$DOCS_DIR"/BTCPayServer/ "GLOSSARY.md"
update_external "$DOCS_DIR/BTCPayServer/LocalDevSetup.md" https://github.com/btcpayserver/btcpayserver https://github.com/btcpayserver/btcpayserver/edit/master "$DOCS_DIR"/BTCPayServer/ "BTCPayServer.Tests/README.md"

for audience in users operators developers; do
  # Capitalize without bash 4's ${var^} so this also runs on macOS's bash 3.2
  target="$DOCS_DIR/$(printf '%s' "${audience:0:1}" | tr '[:lower:]' '[:upper:]')${audience:1}"
  while IFS= read -r -d '' file; do
    path="docs/$audience/${file#${target}/}"
    update_external "$file" https://github.com/btcpayserver/btcpayserver https://github.com/btcpayserver/btcpayserver/edit/master "$target/" "$path"
  done < <(find "$target" -type f -name '*.md' -print0)
done

# Preserve canonical cross-audience links after mapping source directories to public paths.
sed -ie 's$../operators/$../Operators/$g' "$DOCS_DIR/Users/README.md"
sed -ie 's$../users/$../Users/$g' "$DOCS_DIR/Operators/README.md"

# Vault

echo "Setup dependency: Vault"

rm -rf "$DOCS_DIR/Vault"
mkdir -p "$DOCS_DIR/Vault"

if [ ! -d "$VAULT_DIR" ]; then
  git clone https://github.com/btcpayserver/BTCPayServer.Vault.git "$VAULT_DIR"
else
  cd "$VAULT_DIR" && git checkout master && git pull
fi

cd "$VAULT_DIR"
cp -r README.md docs/* "$DOCS_DIR/Vault"
sed -ie 's$(docs/$(./$g' "$DOCS_DIR/Vault/README.md"
for file in "$DOCS_DIR"/Vault/*.md; do
  update_external "$file" https://github.com/btcpayserver/BTCPayServer.Vault https://github.com/btcpayserver/BTCPayServer.Vault/edit/master "$DOCS_DIR"/Vault/
done

# Configurator

echo "Setup dependency: Configurator"

rm -rf "$DOCS_DIR/Configurator"
mkdir -p "$DOCS_DIR/Configurator"

if [ ! -d "$CONFIGURATOR_DIR" ]; then
  git clone https://github.com/btcpayserver/btcpayserver-configurator.git "$CONFIGURATOR_DIR"
else
  cd "$CONFIGURATOR_DIR" && git checkout master && git pull
fi

cd "$CONFIGURATOR_DIR"
cp -r README.md docs/* "$DOCS_DIR/Configurator"
sed -ie 's$(./docs/$(./$g' "$DOCS_DIR/Configurator/README.md"
for file in "$DOCS_DIR"/Configurator/*.md; do
  update_external "$file" https://github.com/btcpayserver/btcpayserver-configurator https://github.com/btcpayserver/btcpayserver-configurator/edit/master "$DOCS_DIR"/Configurator/
done

# Docker

echo "Setup dependency: Docker"

rm -rf "$DOCS_DIR/Docker"
mkdir -p "$DOCS_DIR/Docker"

if [ ! -d "$DOCKER_DIR" ]; then
  git clone --depth 1 https://github.com/btcpayserver/btcpayserver-docker.git "$DOCKER_DIR"
elif [ -z "$BTCPAYSERVER_DOCKER_DIR" ]; then
  cd "$DOCKER_DIR" && git checkout master && git pull
fi

cd "$DOCKER_DIR"
cp -r docs/* "$DOCS_DIR/Docker"
cp -r docs/img/* "$DOCS_DIR/img"
cp contrib/FastSync/README.md "$DOCS_DIR/Docker/fastsync.md"
sed -ie 's$(./README.md#$(./fastsync.md#$g' "$DOCS_DIR/Docker/fastsync.md"
sed -ie 's$(utxo-sets)$(https://github.com/btcpayserver/btcpayserver-docker/blob/master/contrib/FastSync/utxo-sets)$g' "$DOCS_DIR/Docker/fastsync.md"
sed -ie 's$(load-utxo-set.sh)$(https://github.com/btcpayserver/btcpayserver-docker/blob/master/contrib/FastSync/load-utxo-set.sh)$g' "$DOCS_DIR/Docker/fastsync.md"
sed -ie 's$(save-utxo-set.sh)$(https://github.com/btcpayserver/btcpayserver-docker/blob/master/contrib/FastSync/save-utxo-set.sh)$g' "$DOCS_DIR/Docker/fastsync.md"
sed -ie 's$(sigs/NicolasDorier.utxo-sets.asc)$(https://github.com/btcpayserver/btcpayserver-docker/blob/master/contrib/FastSync/sigs/NicolasDorier.utxo-sets.asc)$g' "$DOCS_DIR/Docker/fastsync.md"
for file in "$DOCS_DIR"/Docker/*.md; do
  filename="${file#${DOCS_DIR}/Docker/}"
  if [[ "$filename" == "fastsync.md" ]]; then
    source_path="contrib/FastSync/README.md"
  else
    source_path="docs/$filename"
  fi
  update_external "$file" https://github.com/btcpayserver/btcpayserver-docker https://github.com/btcpayserver/btcpayserver-docker/edit/master "$DOCS_DIR"/Docker/ "$source_path" true
done

# Zapier

echo "Setup dependency: Zapier"

rm -rf "$DOCS_DIR/Zapier"
mkdir -p "$DOCS_DIR/Zapier"

if [ ! -d "$ZAPIER_DIR" ]; then
  git clone --depth 1 https://github.com/btcpayserver/zapier.git "$ZAPIER_DIR"
else
  cd "$ZAPIER_DIR" && git checkout master && git pull
fi

cd "$ZAPIER_DIR"
cp -r README.md doc/* "$DOCS_DIR/Zapier"
sed -ie 's$(./doc/$(./$g' "$DOCS_DIR/Zapier/README.md"
for file in "$DOCS_DIR"/Zapier/*.md; do
  update_external "$file" https://github.com/btcpayserver/zapier https://github.com/btcpayserver/zapier/edit/master "$DOCS_DIR"/Zapier/
done

# Drupal

echo "Setup dependency: Drupal"

rm -rf "$DOCS_DIR/Drupal"
mkdir -p "$DOCS_DIR/Drupal"

if [ ! -d "$DRUPAL_DIR" ]; then
  git clone --depth 1 https://github.com/btcpayserver/commerce_btcpay.git "$DRUPAL_DIR"
else
  cd "$DRUPAL_DIR" && git checkout 3.x && git pull
fi

cd "$DRUPAL_DIR"
cp -r README.md "$DOCS_DIR/Drupal"
for file in "$DOCS_DIR"/Drupal/*.md; do
  update_external "$file" https://github.com/btcpayserver/commerce_btcpay https://github.com/btcpayserver/commerce_btcpay/edit/3.x "$DOCS_DIR"/Drupal/
done

# Smartstore

echo "Setup dependency: Smartstore"

rm -rf "$DOCS_DIR/Smartstore"
mkdir -p "$DOCS_DIR/Smartstore"

if [ ! -d "$SMARTSTORE_DIR" ]; then
  git clone --depth 1 https://github.com/btcpayserver/Smartstore.BTCPayServer.git "$SMARTSTORE_DIR"
else
  cd "$SMARTSTORE_DIR" && git checkout main && git pull
fi

cd "$SMARTSTORE_DIR"
cp -r src/Smartstore.Modules/Smartstore.BTCPayServer/README.md "$DOCS_DIR/Smartstore"
for file in "$DOCS_DIR"/Smartstore/*.md; do
  update_external "$file" https://github.com/btcpayserver/Smartstore.BTCPayServer https://github.com/btcpayserver/Smartstore.BTCPayServer/edit/main "$DOCS_DIR"/Smartstore/
done

# Grandnode

echo "Setup dependency: Grandnode"

rm -rf "$DOCS_DIR/Grandnode"
mkdir -p "$DOCS_DIR/Grandnode"

if [ ! -d "$GRANDNODE_DIR" ]; then
  git clone --depth 1 https://github.com/btcpayserver/grandnode.git "$GRANDNODE_DIR"
else
  cd "$GRANDNODE_DIR" && git checkout main && git pull
fi

cd "$GRANDNODE_DIR"
cp -r README.md "$DOCS_DIR/Grandnode"
for file in "$DOCS_DIR"/Grandnode/*.md; do
  update_external "$file" https://github.com/btcpayserver/grandnode https://github.com/btcpayserver/grandnode/edit/main "$DOCS_DIR"/Grandnode/
done

# Nopcommerce

echo "Setup dependency: Nopcommerce"

rm -rf "$DOCS_DIR/Nopcommerce"
mkdir -p "$DOCS_DIR/Nopcommerce"

if [ ! -d "$NOPCOMMERCE_DIR" ]; then
  git clone --depth 1 https://github.com/btcpayserver/nopcommerce.git "$NOPCOMMERCE_DIR"
else
  cd "$NOPCOMMERCE_DIR" && git checkout main && git pull
fi

cd "$NOPCOMMERCE_DIR"
cp -r README.md "$DOCS_DIR/Nopcommerce"
for file in "$DOCS_DIR"/Nopcommerce/*.md; do
  update_external "$file" https://github.com/btcpayserver/nopcommerce https://github.com/btcpayserver/nopcommerce/edit/main "$DOCS_DIR"/Nopcommerce/
done

# Wix
echo "Setup dependency: Wix"

rm -rf "$DOCS_DIR/Wix"
mkdir -p "$DOCS_DIR/Wix"

if [ ! -d "$WIX_DIR" ]; then
  git clone --depth 1 https://github.com/btcpayserver/wix.git "$WIX_DIR"
else
  cd "$WIX_DIR" && git checkout main && git pull
fi

cd "$WIX_DIR"
cp -r README.md img "$DOCS_DIR/Wix"
for file in "$DOCS_DIR"/Wix/*.md; do
  update_external "$file" https://github.com/btcpayserver/wix https://github.com/btcpayserver/wix/edit/main "$DOCS_DIR"/Wix/
done

# Xenforo

echo "Setup dependency: Xenforo"

rm -rf "$DOCS_DIR/Xenforo"
mkdir -p "$DOCS_DIR/Xenforo"

if [ ! -d "$XENFORO_DIR" ]; then
  git clone --depth 1 https://github.com/btcpayserver/xenforo.git "$XENFORO_DIR"
else
  cd "$XENFORO_DIR" && git checkout main && git pull
fi

cd "$XENFORO_DIR"
cp -r README.md "$DOCS_DIR/Xenforo"
for file in "$DOCS_DIR"/Xenforo/*.md; do
  update_external "$file" https://github.com/btcpayserver/xenforo https://github.com/btcpayserver/xenforo/edit/main "$DOCS_DIR"/Xenforo/
done

# Odoo

echo "Setup dependency: Odoo 16, 17 and 18"

rm -rf "$DOCS_DIR/Odoo"
mkdir -p "$DOCS_DIR/Odoo"

if [ ! -d "$ODOO_DIR" ]; then
  git clone https://github.com/btcpayserver/odoo.git "$ODOO_DIR"
else
  cd "$ODOO_DIR" && git checkout 18.0 && git pull
fi

cd "$ODOO_DIR"
cp -r payment_btcpayserver/README.md "$DOCS_DIR/Odoo"
for file in "$DOCS_DIR"/Odoo/*.md; do
  update_external "$file" https://github.com/btcpayserver/odoo https://github.com/btcpayserver/odoo/edit/18.0 "$DOCS_DIR"/Odoo/
done

# Tobe' plugins

echo "Setup dependency: Tobses' plugins"

rm -rf "$DOCS_DIR/BigCommerce"
mkdir -p "$DOCS_DIR/BigCommerce"

rm -rf "$DOCS_DIR/Ghost"
mkdir -p "$DOCS_DIR/Ghost"

if [ ! -d "$TOBSES_DIR" ]; then
  git clone --depth 1 https://github.com/TChukwuleta/BTCPayServerPlugins.git "$TOBSES_DIR"
else
  cd "$TOBSES_DIR" && git checkout main && git pull
fi

cd "$TOBSES_DIR/Plugins/BTCPayServer.Plugins.BigCommercePlugin"

cp -r README.md "$DOCS_DIR/BigCommerce"
for file in "$DOCS_DIR"/BigCommerce/*.md; do
  update_external "$file" https://github.com/TChukwuleta/BTCPayServerPlugins/tree/main/Plugins/BTCPayServer.Plugins.BigCommercePlugin https://github.com/TChukwuleta/BTCPayServerPlugins/edit/main/Plugins/BTCPayServer.Plugins.BigCommercePlugin "$DOCS_DIR"/BigCommerce/
done

cd "$TOBSES_DIR/Plugins/BTCPayServer.Plugins.GhostPlugin"

cp -r README.md img "$DOCS_DIR/Ghost"
sed -ie 's$(Deployment.md)$(/Deployment/)$g; s$(CreateStore.md)$(/Users/account-and-store-setup/#create-a-store)$g; s$(WalletSetup.md)$(/Users/wallet-setup/#set-up-a-wallet)$g' "$DOCS_DIR/Ghost/README.md"
for file in "$DOCS_DIR"/Ghost/*.md; do
  update_external "$file" https://github.com/TChukwuleta/BTCPayServerPlugins/tree/main/Plugins/BTCPayServer.Plugins.GhostPlugin https://github.com/TChukwuleta/BTCPayServerPlugins/edit/main/Plugins/BTCPayServer.Plugins.GhostPlugin "$DOCS_DIR"/Ghost/
done

# Nisaba plugins

echo "Setup dependency: Nisaba plugins"

rm -rf "$DOCS_DIR/Ecwid"
mkdir -p "$DOCS_DIR/Ecwid"

if [ ! -d "$NISABA_DIR" ]; then
  git clone --depth 1 https://github.com/Nisaba/btcpayserver-plugins.git "$NISABA_DIR"
else
  cd "$NISABA_DIR" && git checkout master && git pull
fi

# Ecwid
cd "$NISABA_DIR/BTCPayServer.Plugins.Ecwid"

cp -r README.md "$DOCS_DIR/Ecwid"
cp -r docs/ "$DOCS_DIR/Ecwid"
for file in "$DOCS_DIR"/Ecwid/*.md; do
  update_external "$file" https://github.com/Nisaba/btcpayserver-plugins/master/Plugins/BTCPayServer.Plugins.Ecwid https://github.com/Nisaba/btcpayserver-plugins/edit/master/BTCPayServer.Plugins.Ecwid "$DOCS_DIR"/Ecwid/
done


# Swagger

# BTCPay Swagger: Checkout latest release tag, so that we do not publish docs for unreleased APIs yet

cd "$BTCPAYSERVER_DIR"

git checkout $(git tag --sort -version:refname | awk 'match($0, /^v[0-9]+\.[0-9]+\.[0-9]+$/)' | head -n 1)

# Swagger
if command -v jq >/dev/null 2>&1; then
  swagger_file="$PUBLIC_DIR/API/Greenfield/v1/swagger.json"
  jq -rs --rawfile introduction "$BASE_DIR/swagger/instance-api.md" 'def deepmerge(a;b):
  reduce b[] as $item (a;
    reduce ($item | keys_unsorted[]) as $key (.;
      $item[$key] as $val | ($val | type) as $type | .[$key] = if ($type == "object") then
        deepmerge({}; [if .[$key] == null then {} else .[$key] end, $val])
      elif ($type == "array") then
        (.[$key] + $val | unique)
      else
        $val
      end)
    );
  deepmerge({}; .) | .info.description = ($introduction + "\n\n" + .info.description)' BTCPayServer/wwwroot/swagger/v1/*.json $BASE_DIR/swagger/btcpay.json > $swagger_file

  # report but don't stop on error
  set +e
  REDOCLY_TELEMETRY=off npx @redocly/cli lint $swagger_file
  set -e
fi

# We need the base file to be able to generate the swagger for the plugins
cp BTCPayServer/wwwroot/swagger/v1/swagger.template.json $BASE_DIR/swagger/plugins/btcpay.json

# Plugin Swagger

cd $BASE_DIR

if command -v jq >/dev/null 2>&1; then
  swagger_file="$PUBLIC_DIR/API/Greenfield/Plugins/swagger.json"
  jq -rs 'def deepmerge(a;b):
  reduce b[] as $item (a;
    reduce ($item | keys_unsorted[]) as $key (.;
      $item[$key] as $val | ($val | type) as $type | .[$key] = if ($type == "object") then
        deepmerge({}; [if .[$key] == null then {} else .[$key] end, $val])
      elif ($type == "array") then
        (.[$key] + $val | unique)
      else
        $val
      end)
    );
  deepmerge({}; .)' swagger/plugins/btcpay.json swagger/plugins.json swagger/plugins/**/*.json > $swagger_file

  # report but don't stop on error
  set +e
  REDOCLY_TELEMETRY=off npx @redocly/cli lint $swagger_file --skip-rule=no-unused-components
  set -e
fi
