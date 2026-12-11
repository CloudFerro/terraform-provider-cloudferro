# Demo

A cluster with one static node pool and one autoscaling node pool with labels and taints.

`kubernetes.tf` shows how to use the cluster's `kubeconfig` attribute to configure the
`kubernetes` and `helm` providers:

- an nginx deployment created with the kubernetes provider, pinned to the static pool
  through its `pool=static` label,
- the podinfo helm chart, pinned to the autoscale pool and tolerating its `workload=batch` taint.

The providers are configured from a cluster created in the same apply. This works for a single
`terraform apply`, but if the cluster has to be replaced, plan the replacement with
`-target=cloudferro_kubernetes_cluster_v1.cluster` first, because the kubernetes and helm providers
can't reach a cluster that doesn't exist yet.

## Backend connection

The provider block is empty, so the connection is taken from the environment:

| Variable            | Description                                                        |
|---------------------|--------------------------------------------------------------------|
| `CLOUDFERRO_HOST`   | Backend `host:port`, e.g. a staging endpoint. Mutually exclusive with `CLOUDFERRO_REGION`. |
| `CLOUDFERRO_REGION` | Region, expands to `managed-kubernetes.<region>.cloudferro.com`.  |
| `CLOUDFERRO_TOKEN`  | API token.                                                         |
| `CLOUDFERRO_CERT`   | Optional path to an extra CA bundle, e.g. for a staging certificate. |

These can go in the repo root `.env`, which `.envrc` loads via direnv.

## Inputs

Every input has a default and can be overridden with `TF_VAR_<name>`,
e.g. `TF_VAR_kubernetes_version=1.31.4` or `TF_VAR_volume_size_gib=50`.
See `variables.tf` for the full list.

## Running against a local build

```sh
make dev-install
cd examples/demo
export CLOUDFERRO_HOST=... CLOUDFERRO_TOKEN=...
terraform init
terraform apply
terraform output -raw kubeconfig > ~/.kube/tf-demo.yaml
terraform destroy
```

`terraform init` still installs the kubernetes and helm providers. The cloudferro provider is
taken from `dev_overrides`.

`make dev-install` only supports macOS (darwin_arm64) for now.
