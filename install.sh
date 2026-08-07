#! /bin/bash -x
set -euo pipefail

oc apply -f ./manifests/namespace-openshift-devspaces.yaml
oc apply -f ./manifests/operatorgroup-openshift-devspaces.yaml
oc apply -f ./manifests/subscription-devspaces.yaml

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
oc apply -f ./manifests/checluster.yaml
