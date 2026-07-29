#! /bin/bash -x 

oc apply -f ./manifests/getting-started-samples.yaml
oc apply -f ./manifests/ai-tool-registry.yaml
oc apply -f ./manifests/checluster.yaml
