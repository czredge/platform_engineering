# Try it: a managed cluster, and access without keys

**Cost:** the control plane charges by the hour from the moment it exists; so do the two nodes and the NAT gateway. If you build it, destroy it all the same day.

## 1. At minimum: read the example

Read `cluster.tf` and `identity.tf`, and write down:

| Question | Your answer |
|---|---|
| What does it create? | <control plane, node group of 2–3 nodes, IAM roles, registry, ...> |
| What does the provider run, and what do you own? | |
| Who can get in, and how? | <your daily role, through an access entry; nobody has a shared admin file> |
| What does it cost per hour? | <control plane + 2 × node size + NAT gateway, from the pricing page> |

## 2. Find the two trust links

- In `identity.tf`, the `ci_trust` policy: the token must come from GitHub (`aud = sts.amazonaws.com`) **and** from one repository and branch (`sub = repo:<owner>/<name>:ref:refs/heads/main`). Change either, and the swap is refused.
- In `github-workflow-example.yml`, the line that lets the job request a token: `permissions: id-token: write`.
- The uploads pod: `aws_eks_pod_identity_association` maps service account `uploads` in namespace `shop` to a role that can read one bucket.

## 3. If your budget allows: build it for one session

```
export TF_VAR_owner=your-name TF_VAR_delete_by=2026-12-31 TF_VAR_region=eu-west-1
cd ../clv2 && tofu apply -var-file=example.tfvars -var create_nat_gateway=true
cd ../clv6 && tofu init
tofu apply -var admin_principal_arn=<your Identity Center admin role ARN> \
           -var 'api_allowed_cidrs=["<your public IP>/32"]' \
           -var github_repo=<owner>/<repo> \
           -var uploads_bucket=<a bucket name, e.g. from CL-V7>
$(tofu output -raw kubeconfig_command)
kubectl get nodes -L topology.kubernetes.io/zone      # two nodes, two zones
```

Your admin role ARN: in IAM → Roles, open the role whose name starts with `AWSReservedSSO_AdministratorAccess_`, and copy its ARN. `aws sts get-caller-identity` shows the same role as an assumed-role ARN.

## 4. Deploy the shop chart, look around, destroy

Install the shop's chart from P4-V10 with a values file for this cluster: images from the ECR registry (`tofu output registry`), the provider's storage class (`gp2` or `gp3`), and a `LoadBalancer` service or the AWS Load Balancer Controller for the gateway. Then:

```
helm uninstall shop -n shop
tofu destroy ...                       # same -var values as the apply
cd ../clv2 && tofu destroy -var-file=example.tfvars
```

## 5. Or a free trial

Some providers waive or credit the control-plane fee: at the time of writing, AKS's free tier has no cluster management fee, and GKE gives a monthly credit that covers one zonal or Autopilot cluster's fee. Check each provider's current offer (links in `clv1/try-it.md`). Nodes still cost money.

## Other clouds

| | AWS | Azure | Google Cloud | Alibaba Cloud |
|---|---|---|---|---|
| Service | EKS | AKS | GKE | ACK |
| People | Access entries | Entra ID | IAM | RAM |
| Pods | EKS Pod Identity | Workload Identity | Workload Identity Federation | RAM roles for service accounts |
| Pipeline | OIDC provider + role | Federated credential on an app | Workload Identity Federation pool | OIDC provider + RAM role |
