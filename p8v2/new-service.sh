#!/usr/bin/env bash
# new-service.sh <name> <team>: the golden path. Creates the service's repository from the template, then opens one
# pull request to cluster-config for its namespace, quota, defaults, access and Argo CD app. No tickets.
set -euo pipefail
name=${1:?name}; team=${2:?team}
[[ $name =~ ^[a-z][a-z0-9-]{1,30}$ ]] || { echo "name: lowercase letters, digits and dashes"; exit 1; }
cd "$(dirname "$0")"; HERE=$(pwd)
# your clone of the cluster-config repository (P5-V4); set CLUSTER_CONFIG if it lives elsewhere
CLUSTER_CONFIG=${CLUSTER_CONFIG:-$HOME/cluster-config}
API=http://192.0.2.2:3000/api/v1
api() { curl -sf -H "Authorization: token $(cat ~/.config/gitea/token)" -H 'Content-Type: application/json' "$@"; }

# 1. the repository, generated from the template (Gitea fills in the service's name)
api -X POST $API/repos/platform/service-template/generate -d "{\"owner\":\"platform\",\"name\":\"$name\",\"git_content\":true}" >/dev/null
echo "repository:   http://git.lab.example:3000/platform/$name"

# 2. the owner goes into the catalog file
tmp=$(mktemp -d); git clone -q "http://192.0.2.2:3000/platform/$name.git" "$tmp/$name"
(cd "$tmp/$name" && sed -i "s/^owner: TEAM/owner: $team/" catalog-info.yaml && git commit -qam "catalog: owned by $team" && git push -q)
rm -rf "$tmp"

# 3. the tenant, as one pull request to cluster-config
cd "$CLUSTER_CONFIG" && git switch -q main && git pull -q && git switch -q -c "new-service-$name"
sed -e "s/NAME/$name/g" -e "s/TEAM/$team/g" "$HERE/tenant.yaml.tmpl" > "apps/$name.yaml"
git add "apps/$name.yaml" && git commit -qm "new service: $name (team $team)" && git push -q origin "new-service-$name" 2>/dev/null
api -X POST $API/repos/platform/cluster-config/pulls \
  -d "{\"title\":\"new service: $name (team $team)\",\"head\":\"new-service-$name\",\"base\":\"main\"}" | jq -r '"pull request: \(.html_url)"'
git switch -q main
