---
name: run-demo
description: Build the provider locally and run the examples/demo Terraform configuration against a real CloudFerro backend to verify a change end to end. Use when the user agrees to run the demo after a code change, or asks to run/test/apply the demo.
---

# Run the demo

`examples/demo` creates a real cluster with two node pools plus kubernetes/helm workloads. It
costs money and takes a while, so only run it after the user said yes.

## Steps

1. Check the backend connection is configured: `CLOUDFERRO_TOKEN` and one of `CLOUDFERRO_HOST` /
   `CLOUDFERRO_REGION` (optionally `CLOUDFERRO_CERT`). They usually come from the repo root `.env`
   via direnv. If they're missing, stop and ask the user to set them — never print the token.
2. Build and install the provider: `make dev-install`. The cloudferro provider is then picked up
   from `dev_overrides` in `~/.terraformrc`, so `terraform init` only fetches kubernetes and helm.
   This only works on macOS (darwin_arm64) for now: the target creates a `darwin_arm64` placeholder
   in the `/tmp/tf-workaround` mirror.
3. In `examples/demo`:
   - `terraform init` (skip if `.terraform/` is already there and providers haven't changed)
   - `terraform plan` — show the user the summary and point out anything unexpected related to the
     change (e.g. forced replacements, perpetual diffs).
   - `terraform apply -auto-approve` — run in the background, it takes many minutes.
4. Exercise the change: if it touched an attribute, edit the relevant value (via `TF_VAR_<name>`
   or the HCL), then `terraform plan` / `apply` again and confirm the update path works and a
   follow-up `terraform plan` shows no changes.
5. Report the result, including any backend `x-request-id` from failures.
6. Ask the user whether to `terraform destroy` now or keep the cluster for manual testing. Don't
   leave the decision implicit — the resources keep billing.

## Notes

- If the cluster has to be replaced, plan with `-target=cloudferro_kubernetes_cluster_v1.cluster`
  first: the kubernetes and helm providers can't reach a cluster that doesn't exist yet.
