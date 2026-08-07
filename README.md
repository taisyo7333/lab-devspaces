# lab-devspaces

## Prerequisite
* OpenShift Dev Spaces 3.29.0

### Tested Editor
* VS CODE
* VS CODE (ssh)

## Instructions

Install the Red Hat OpenShift Dev Spaces Operator (OLM Subscription in `openshift-devspaces`) and CheCluster:

```sh
./install.sh
```

This applies the namespace, OperatorGroup, Subscription (`stable` / Automatic), waits for the Operator CSV, then applies ConfigMaps and CheCluster. OLM also installs the Dev Workspace Operator as a dependency in `openshift-devspaces`. If Dev Workspace Operator is already installed in another namespace, remove or align it first to avoid conflicting installs.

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

### Configure AI providers (Technology Preview)

Registers **Claude Code**, **Gemini CLI**, **OpenCode**, and **Cursor Agent** via the `ai-tool-registry` ConfigMap. Claude / Gemini / OpenCode use public `quay.io/che-incubator/dashboard-ai/*` images. Cursor uses a custom injector at [quay.io/rh_ee_dinoue/cursor-agent](https://quay.io/repository/rh_ee_dinoue/cursor-agent). Default selection is Claude Code.

| Provider | Binary | API key env | Injector |
| --- | --- | --- | --- |
| Claude Code | `claude` | `ANTHROPIC_API_KEY` | `quay.io/che-incubator/dashboard-ai/claude-code:next` |
| Gemini CLI | `gemini` | `GEMINI_API_KEY` | `quay.io/che-incubator/dashboard-ai/gemini-cli:next` |
| OpenCode | `opencode` | `GOOGLE_GENERATIVE_AI_API_KEY` | `quay.io/che-incubator/dashboard-ai/opencode:next` |
| Cursor Agent | `agent` | `CURSOR_API_KEY` | `quay.io/rh_ee_dinoue/cursor-agent:next` |

#### Build and push Cursor Agent injector

Podman `build` does not support `--push`. Build then push separately (amd64 only):

```sh
podman build --platform linux/amd64 \
  -t quay.io/rh_ee_dinoue/cursor-agent:next \
  -f dockerfiles/cursor-agent/Dockerfile \
  dockerfiles/cursor-agent

podman push quay.io/rh_ee_dinoue/cursor-agent:next
```

1. After building/pushing Cursor and running `./install.sh`, hard-reload the Dashboard and open **Create Workspace**.
2. Confirm the **AI Provider** section lists Claude, Gemini, OpenCode, and Cursor.
3. Set the matching API key in User Preferences / Create Workspace (stored as a Secret in the user namespace; not kept in this repo).
4. Create a workspace with a provider selected, then in a terminal run `which claude`, `which gemini`, `which opencode`, or `which agent`.

To disable the AI Selector widget:

```sh
oc delete configmap ai-tool-registry -n openshift-devspaces
```
