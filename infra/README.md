# Infrastructure

The shop and its KI demo, each at its own address, on AWS in Frankfurt.
The shop runs on SQLite, so there is no database server: one t3.small runs
the shop and its jobs in two containers (`compose.production.yaml`), with the
databases and pictures on one volume.

| File | What it holds |
| --- | --- |
| `network.tf`, `instance.tf` | VPC, the host, port 80 open to CloudFront only |
| `edge.tf` | Certificate, the shop's CloudFront, the preview gate, DNS |
| `demo.tf` | The KI demo: a private bucket behind its own CloudFront |
| `deploy.tf`, `host/deploy.sh` | Registry, secrets, the one command GitHub may start |
| `github.tf` | GitHub signs in to AWS without a stored key, only from `main` |
| `budget.tf` | Cost alarms by email, for the whole account |

## Set up

```sh
aws sso login
export GITHUB_TOKEN=$(gh auth token)
tofu init
tofu plan -var-file=live.tfvars -out=plan
tofu apply plan
```

`live.tfvars` is gitignored and names the zone, the two hostnames, the GitHub owner and
the address for cost alarms.
The GitHub sign-in provider already exists in the account; `github.tf` only reads it.

## Deploy

Actions, Deploy, Run workflow. It needs a green CI run of the same commit, builds the
image, and starts it on the host. The KI demo's page goes up with `tofu apply`.

## Who gets in

Both sites stay locked until `preview_gate = false`. Open each preview link once per browser:

```sh
tofu output -json preview_links
```

`/mcp` stays open to agents, and wants the token from the shop's KI-Zugang page.
