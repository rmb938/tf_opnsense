# tf_opnsense

Terraform for the OPNsense firewall (`https://pfsense.rmb938.me`): filter rules, aliases, Destination NAT,
NPTv6 and the remote syslog destination. Every rule's description says why it exists, and changes go
through a reviewed PR.

Provider: [`browningluke/opnsense`](https://github.com/browningluke/terraform-provider-opnsense), pinned to
an exact version. It is pre-1.0 ("no guarantee of stability", breaking changes until v1.0), so read every
plan in full, and check the changelog before taking a Dependabot bump.

## Desktop only

CI never plans or applies this repo. CI reaches the LAN through OPNsense, so a bad apply from CI could cut
off its own path, and the API key gives full control of the firewall rules. The state bucket
`rmb-lab-tf_opnsense` (from `tf_gcp_rmb-lab`) has no IAM bindings for CI. The PR workflow runs only
`terraform fmt` and `terraform validate`, with no backend and no secrets.

Needs: the 1Password CLI (`op`) signed in through the desktop app integration,
`gcloud auth application-default login` with access to the state bucket, Terraform 1.17.x, and the
step-ca root trusted by the desktop (it signed the GUI cert, and TLS is verified).

```bash
./plan.sh    # load the API key + terraform plan
./apply.sh   # load the API key + terraform apply (shows the plan, asks for "yes")
```
Both read the API key and secret from 1Password (`login.sh`), run `terraform init`, then run terraform
with any extra args. For other commands (`state`, `import`, ...), load the key into your shell:
```bash
eval "$(./login.sh)"
```
The default item is `pfsense.rmb938.me - terraform api key` in vault `Private`, referenced by ID. Set
`OPNSENSE_OP_ITEM=op://<vault>/<item>` to use another API Credential item: the key goes in "key name"
(`username`) and the secret in `credential`.

## API user

A dedicated OPNsense user just for Terraform, not the admin account (System → Access → Users):
- Login shell: none. Set a long random password; it is never used, because only the API key logs in.
- Privileges: only the following. They are the `ACL.xml` entries in opnsense/core 26.7 whose patterns cover the API
  paths the provider calls:
  - `Firewall: Rules` (`api/firewall/filter/*`)
  - `Firewall: Alias: Edit` (`api/firewall/alias/*`)
  - `Firewall: Categories` (`api/firewall/category/*`)
  - `Firewall: NAT: Destination NAT` (`api/firewall/d_nat/*`)
  - `Firewall: NAT: NPTv6` (`api/firewall/npt/*`)
  - `System: Settings: Logging` (`api/syslog/*`, for the remote syslog destination in `syslog.tf`)
- API key: in the user's API keys section, `+`. OPNsense offers the key file (`key=` / `secret=`) for
  download once and doesn't keep the secret. Copy both values into a 1Password API Credential item (key → "key
  name", secret → "credential", plus the OPNsense hostname), then delete the downloaded file.

If a plan fails with a 403, the provider needs a privilege missing from this list. Add only that one and
note it here.

## Logging

Every rule here logs except "Allow DNS to firewall for All" (see `filter.tf`, "Logging"), and `syslog.tf`
sends the filter log to Elasticsearch. OPNsense's automatic rules log through settings the provider can't
set, so they're kept by hand in Firewall → Settings, Logging tab:
- Default block: on
- Default pass: on

DNS is logged by Unbound instead, one line per reply, sent on by `syslog.tf` (program `unbound`). The
provider's Unbound settings resource would reset the settings it doesn't set, so this is also kept by hand,
in Services → Unbound DNS → Advanced:
- Log Replies (`log-replies`): on
- Log Queries (`log-queries`): off (the reply line already has the query, plus rcode, time and cache hit)
- Log Tag Query and Reply (`log-tag-queryreply`): off (Elastic's pipeline doesn't parse the tagged lines)

## Rollback

Before each apply, note the newest entry in System → Configuration → History. If an apply breaks
something, restore that entry there (from the console if the GUI can't be reached), then fix the code so
the next plan matches what is running. Keep the console within reach for any apply that touches rules on
the interface you're connected through.
