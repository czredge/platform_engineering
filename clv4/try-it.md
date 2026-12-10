# Try it: a load balancer across two zones

**Cost:** the load balancer charges by the hour from the moment it exists; the two small servers may be covered by your free offer. Destroy everything the same day.

Prefer clicking? AWS's own tutorial builds the same thing in the console: search the Elastic Load Balancing documentation for "Create an Application Load Balancer".

## 1. Apply the three examples, in order

```
export TF_VAR_owner=your-name TF_VAR_delete_by=2026-12-31 TF_VAR_region=eu-west-1
cd clv2                 && tofu init && tofu apply -var-file=example.tfvars
cd ../clv3/access       && tofu init && tofu apply
cd ../../clv4/load-balancer && tofu init && tofu apply
```

The last apply prints the `url`. Give the targets a minute or two to pass two health checks.

## 2. Both servers answer

```
URL=$(tofu output -raw url)
for i in $(seq 10); do curl -s "$URL"; done      # hello from ... two different names
```

## 3. Stop one server, and keep refreshing

```
aws ec2 stop-instances --instance-ids <one id from: tofu output servers>
while true; do date +%T; curl -s -m 2 "$URL"; sleep 1; done
```

In the console, EC2 → Target groups → `lab-web` → Targets: the stopped server turns *unhealthy* after two failed checks (about 20 seconds), then the load balancer stops sending it traffic. Your loop keeps getting answers, all from the other server. Note how many requests failed during the switch, if any.

## 4. Destroy everything, the same day, in reverse order

```
tofu destroy                                         # clv4/load-balancer
cd ../../clv3/access && tofu destroy
cd ../../clv2 && tofu destroy -var-file=example.tfvars
```

## With HTTPS

If you have a domain in Route 53: request a certificate in ACM for `app.<your-domain>`, validate it through DNS, then `tofu apply -var certificate_arn=<its ARN>`, and add a record for `app.<your-domain>` pointing to the load balancer. HTTP then redirects to HTTPS.

## Other clouds

Azure: Application Gateway (HTTP) or Azure Load Balancer (TCP/UDP). Google Cloud: an external Application Load Balancer, which can be global. Alibaba Cloud: ALB or NLB, from Server Load Balancer.
