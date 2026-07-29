# lab-devspaces

## Prerequisite
* OpenShift Dev Spaces 3.29.0

### Tested Editor
* VS CODE
* VS CODE (ssh)

## Instructions

1. Create Nemespace
```sh
oc apply -f ./manifests/namespace-openshift-devspaces.yaml
```

2. Install Red Hat OpenShift Dev Spaces Operator

3. Install CheCluster

```sh
./install.sh
```

### Hide Dashboard Samples

In Dev Spaces 3.29, default Samples (PHP, Quarkus, Go, …) come from the Dashboard **airgap samples** API, not only from the `getting-started-samples` ConfigMap. An empty ConfigMap alone does not hide them.

This lab hides Samples by:

1. `spec.components.devfileRegistry.disableInternalRegistry: true` in CheCluster — skips airgap / getting-started sample loading
2. Empty `getting-started-samples` ConfigMap — keeps custom sample list empty if the internal registry is re-enabled later

After `./install.sh`, hard-reload the Dashboard Create Workspace page. You may still see **Empty Workspace** (embedded registry); the language/tech Samples should be gone.

If the Dashboard does not pick up CheCluster changes, restart it:

```sh
oc rollout restart deployment/devspaces-dashboard -n openshift-devspaces
```
