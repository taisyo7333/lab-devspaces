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
