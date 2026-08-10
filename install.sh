#! /bin/bash -x
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

if [[ ! -f .env ]]; then
  echo "Missing .env. Copy .env.example to .env and set GITHUB_OAUTH_CLIENT_ID / GITHUB_OAUTH_CLIENT_SECRET." >&2
  exit 1
fi

if ! command -v envsubst >/dev/null 2>&1; then
  echo "envsubst is required (install gettext)." >&2
  exit 1
fi

set -a
# shellcheck disable=SC1091
source .env
set +a

if [[ -z "${GITHUB_OAUTH_CLIENT_ID:-}" || -z "${GITHUB_OAUTH_CLIENT_SECRET:-}" ]]; then
  echo "GITHUB_OAUTH_CLIENT_ID and GITHUB_OAUTH_CLIENT_SECRET must be set in .env." >&2
  exit 1
fi

oc apply -f ./manifests/devspaces-operator.yaml

echo "Waiting for Dev Spaces Operator CSV to succeed..."
for i in $(seq 1 60); do
  CSV=$(oc get subscription devspaces -n openshift-devspaces -o jsonpath='{.status.installedCSV}' 2>/dev/null || true)
  if [[ -n "${CSV}" ]]; then
    PHASE=$(oc get csv "${CSV}" -n openshift-devspaces -o jsonpath='{.status.phase}' 2>/dev/null || true)
    if [[ "${PHASE}" == "Succeeded" ]]; then
      echo "CSV ${CSV} is Succeeded"
      break
    fi
  fi
  if [[ "${i}" -eq 60 ]]; then
    echo "Timed out waiting for Dev Spaces Operator CSV" >&2
    exit 1
  fi
  sleep 10
done

oc apply -f ./manifests/getting-started-samples.yaml
oc apply -f ./manifests/ai-tool-registry.yaml

# This is for private repository access
echo "Applying GitHub OAuth Secret from template..."
envsubst '${GITHUB_OAUTH_CLIENT_ID} ${GITHUB_OAUTH_CLIENT_SECRET}' \
  < ./manifests/github-oauth-config.yaml.template \
  | oc apply -f -

oc apply -f ./manifests/checluster.yaml

echo "Waiting for CheCluster to become Active..."
for i in $(seq 1 90); do
  PHASE=$(oc get checluster/devspaces -n openshift-devspaces -o jsonpath='{.status.chePhase}' 2>/dev/null || true)
  if [[ "${PHASE}" == "Active" ]]; then
    echo "CheCluster is Active"
    CHE_URL=$(oc get checluster/devspaces -n openshift-devspaces -o jsonpath='{.status.cheURL}' 2>/dev/null || true)
    if [[ -n "${CHE_URL}" ]]; then
      echo "Dashboard URL: ${CHE_URL}"
    fi
    break
  fi
  if [[ "${i}" -eq 90 ]]; then
    echo "Timed out waiting for CheCluster to become Active" >&2
    exit 1
  fi
  sleep 10
done
