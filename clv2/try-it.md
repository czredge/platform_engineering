# Try it: a two-zone network, as code

You need OpenTofu (or Terraform: replace `tofu` with `terraform`), the AWS CLI, and your daily single sign-on user from CL-V1.

## 1. Plan it on paper first

| | Zone A | Zone B |
|---|---|---|
| Region | <e.g. eu-west-1> | |
| VPC range | `10.20.0.0/16` | |
| Public | `10.20.0.0/24` | `10.20.1.0/24` |
| Private | `10.20.10.0/24` | `10.20.11.0/24` |

The code works the ranges out with `cidrsubnet(var.vpc_cidr, 8, n)`: n = 0 and 1 for public, 10 and 11 for private.

## 2. Sign in as your daily user

```
aws configure sso           # once: your access portal URL, region, and a profile name, e.g. lab
aws sso login --profile lab
export AWS_PROFILE=lab
aws sts get-caller-identity # an assumed role from Identity Center, not root
```

## 3. Apply

Edit `example.tfvars` (your name, a delete-by date, your region), then:

```
tofu init
tofu plan -var-file=example.tfvars      # read it: 12 resources, and no NAT gateway
tofu apply -var-file=example.tfvars
```

## 4. Look in the console

VPC → Subnets, then Route tables. The public route table has `0.0.0.0/0 → igw-...`; the private one has only the local route. So the public subnets can reach the internet, and the private ones can't, until a NAT gateway is added.

## 5. Destroy

```
tofu destroy -var-file=example.tfvars
```

Check billing the next day: with the NAT gateway off, there should be no charge.

## Other clouds

Azure: a virtual network with subnets (`azurerm_virtual_network`, `azurerm_subnet`). Google Cloud: a global VPC network with regional subnets (`google_compute_network`, `google_compute_subnetwork`). Alibaba Cloud: a VPC with vSwitches (`alicloud_vpc`, `alicloud_vswitch`).
