# Try it: one cloud account, set up safely

Pick **one** provider. The steps are the same ideas on each; only the menu names change. Consoles move things around often: if a menu doesn't match, use the console's search box.

Free offers change. Check the current one before you start, and read what it covers and for how long:

| Provider | Free offer | Pricing calculator |
|---|---|---|
| AWS | https://aws.amazon.com/free/ | https://calculator.aws/ |
| Azure | https://azure.microsoft.com/free/ | https://azure.microsoft.com/pricing/calculator/ |
| Google Cloud | https://cloud.google.com/free | https://cloud.google.com/products/calculator |
| Alibaba Cloud | https://www.alibabacloud.com/free | https://www.alibabacloud.com/pricing-calculator |

## The six steps, on each provider

| Step | AWS | Azure | Google Cloud | Alibaba Cloud |
|---|---|---|---|---|
| 1. Open the account | Sign up; the email address becomes the root user | Sign up; you become the subscription owner | Sign up; create one project for the lab | Sign up; the account is the root account |
| 2. MFA for the owner | Root user → Security credentials → Assign MFA device | Entra ID → your user → Authentication methods (or Security defaults on) | Google account → Security → 2-Step Verification | Account → Security settings → MFA |
| 3. Budget alert, $10, at 80% and 100% | Billing → Budgets → Create budget | Cost Management → Budgets | Billing → Budgets & alerts | Expenses → Budgets / spending alerts |
| 4. Admin group, and your daily user through single sign-on | IAM Identity Center → enable → Groups (`Admins`) → Users → Permission set `AdministratorAccess` assigned to the group | Entra ID → Groups → `Admins`; add your daily user; give the group Owner (or Contributor) on the subscription | IAM → Grant access to a Google group with the Owner (or Editor) role on the project | RAM → Groups → `Admins` with `AdministratorAccess`; RAM users sign in through the RAM user logon URL |
| 5. Root has no access keys | IAM → Security credentials (root) → Access keys: none | Not applicable: there's no root key; check no service principal has a secret you don't know about | Not applicable; check IAM → Service accounts → Keys: none you didn't create | Root account → AccessKey management: none |
| 6. Write down your daily identity | Your Identity Center user, signing in at the access portal URL | Your Entra ID user | Your Google account in the group | Your RAM user |

**Cost:** none, if you do only these steps.

## Check yourself

- Sign out, then sign in at the single sign-on portal as your daily user. You see the account and your admin access.
- Try the owner sign-in: it asks for the MFA code.
- The budget page shows your $10 budget and two alert thresholds.

## Where to keep the owner credentials

In a password manager, with the MFA device or recovery codes stored separately. You use the owner only for the few tasks that need it, such as closing the account.

## The example policy

`example-policy.json` is the policy from the lesson: read-only access to one bucket, `lab-uploads-example`, and nothing else. The bucket name is a placeholder; nothing in this lesson creates it.

`cloud-building-blocks.md` lists what costs money as you build in the rest of the module.
