# b2e-shop

**Live:** the shop, its admin pages and the MCP endpoint, at the website in this repository's About box.
**Sister projects:** [b2e-ai](../../../b2e-ai), the KI demo, replays an incident an AI agent solves over MCP. [b2e-intro](../../../b2e-intro) is the intro page that explains all three.

A small employee shop in Ruby on Rails: staff order phones and tablets, and the administrator runs it from the admin pages or from an AI agent over MCP. The shop and the company, Nordfunk, are made up; the pages are in German.

| Shop | Admin pages |
|---|---|
| ![The shop as an employee sees it](docs/screenshots/shop.webp) | ![The admin page Health](docs/screenshots/admin.webp) |

## Stack

- Rails 8.1 as `rails new` makes it: SQLite, Solid Queue, Solid Cache, Turbo, importmap, Propshaft. No Node, no npm.
- Three gems on top: `bcrypt`, `ruby-vips` and `mcp`.
- Minitest, RuboCop (omakase), Brakeman, bundler-audit.

## Run it

```sh
mise install
bundle install
bin/rails db:setup
bin/rails server      # http://localhost:3000
```

Sample logins, local only: `mitarbeiter@nordfunk.example` / `nordfunk`, `admin@nordfunk.example` / `nordfunk-admin`.

## Checks

`bin/ci` runs everything GitHub Actions runs (`config/ci.rb`):

- RuboCop
- bundler-audit and importmap audit
- Brakeman
- the tests
- the seeds

A deploy only goes ahead for a commit with a green CI run.

## MCP

`POST /mcp` serves 12 tools to the administrator's agent, in `app/tools/`. The token is on the page „KI-Zugang“. Every call is listed under „KI-Aktivität“.

Tools that change the shop are marked destructive, so the agent asks first.

## Infrastructure

`infra/` holds OpenTofu for AWS:

- CloudFront in front of one EC2 t3.small
- the shop's two containers, `app` and `jobs`, from one image
- SQLite on a volume
- deploys over SSM, GitHub OIDC instead of stored keys
- budget alarms

Its README has the details.

## Where things are

| Topic | File |
|---|---|
| All routes | `config/routes.rb` |
| Cart and checkout | `app/models/user.rb`, `app/models/order.rb` |
| MCP tools | `app/tools/` |
| Supplier imports | `app/models/product_import.rb`, `app/jobs/product_import_job.rb` |
| German terms in German text | `docs/GLOSSAR.md` |

Icons: [Heroicons](https://heroicons.com) (MIT, `docs/HEROICONS-LICENSE.txt`). The device pictures are drawings.
