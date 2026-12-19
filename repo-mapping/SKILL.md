---
name: repo-mapping
description: "Repo Mapping: the map of the user's Zoho Repository (ZRepo) repos, each remote link, git remote, local checkout path, default branch and IDs, plus the dependency DAG between them (crmintelligence, ziaagents and ziahub use utilhub; utilhub uses the rabbitmq broker). Use it whenever a ZRepo link or repo name (utilhub, crmintelligence, ziaagents, ziahub, rabbitmq) comes up and you need its local directory, when working out which repos a change affects (for example a utilhub API change that clients must migrate), when migrating call sites across repos, or before running zrepo-review on an MR from another repo. Update it when you find a new repo or dependency."
---

# Repo Mapping

This skill maps each known Zoho Repository repo to its remote and its local checkout, and shows which repos use which. Use the **Dependency DAG** to work out the blast radius of a change and the **Repositories** table to find where to run commands.

## Dependency DAG

An edge `A --> B` means **A uses B**: either B's published library artifact (clients → utilhub) or B as a runtime service (utilhub → the rabbitmq broker).

```mermaid
graph TD
  crmintelligence --> utilhub
  ziaagents --> utilhub
  ziahub --> utilhub
  utilhub --> rabbitmq
```

```
crmintelligence ──┐
ziaagents ────────┼──► utilhub ──► rabbitmq
ziahub ───────────┘
```

| Repo | Uses (depends on) | Used by |
|---|---|---|
| utilhub | rabbitmq | crmintelligence, ziaagents, ziahub |
| crmintelligence | utilhub | — |
| ziaagents | utilhub | — |
| ziahub | utilhub | — |
| rabbitmq | — | utilhub |

**Impact rule:** a breaking change to a public API in a repo means migrating every repo that points to it. A change to `utilhub` (for example `PublisherWrapper.publish`) needs migrating in crmintelligence, ziaagents and ziahub. A change to `rabbitmq` (the broker setup: plugins, exchanges, policies, delay support) can affect utilhub directly and, through it, all three clients. When you find a new dependency, add the edge here.

## Repositories

Use this table to find the right local directory when the user gives a ZRepo link, and to pass `--org-id` / `--repo-id` to the `zrepo-review` skill's `zrepo.py` without auto-resolution. Run `zrepo.py` from inside the local checkout, so it reads that checkout's git remote.

All five live in the `zohocorp` portal (org `zsoid` = `6944`). Web links use the `repository.` host; git remotes use `zrepository.` (it redirects).

| Repo | ZRepo web link (MRs at `#/mergerequest/<N>`) | Git remote (`origin`) | Local checkout | Default branch | repoId |
|---|---|---|---|---|---|
| utilhub | https://repository.zohocorpcloud.in/zohocorp/ziax/utilhub | https://zrepository.zohocorpcloud.in/zohocorp/ziax/utilhub.git | `/Users/akash-21652/Projects/utilhub` | `master` | `26000039888537` |
| crmintelligence | https://repository.zohocorpcloud.in/zohocorp/CRM/crmintelligence | https://zrepository.zohocorpcloud.in/zohocorp/CRM/crmintelligence.git | `/Users/akash-21652/Projects/crmintelligence` | `master` | resolve with `zrepo.py repos` |
| ziaagents | https://repository.zohocorpcloud.in/zohocorp/zia-agents/ziaagents | https://zrepository.zohocorpcloud.in/zohocorp/zia-agents/ziaagents.git | `/Users/akash-21652/Projects/ziaagents` | `main` | resolve with `zrepo.py repos` |
| ziahub | https://repository.zohocorpcloud.in/zohocorp/ziax/ziahub | https://zrepository.zohocorpcloud.in/zohocorp/ziax/ziahub.git | `/Users/akash-21652/Projects/ziahub` | `main` | resolve with `zrepo.py repos` |
| rabbitmq | https://repository.zohocorpcloud.in/zohocorp/ziatalos/rabbitmq | https://zrepository.zohocorpcloud.in/zohocorp/ziatalos/rabbitmq.git | `/Users/akash-21652/Projects/rabbitmq` | `master` | resolve with `zrepo.py repos` |

When you resolve a missing `repoId`, fill it in here.

## How they relate

- **rabbitmq** is the RabbitMQ broker as a third-party component: Docker setup, OAuth proxy, Python tooling and resources. utilhub's `RabbitMQ` module publishes to it and consumes from it, so broker features such as delayed delivery and federation come from here.

- **utilhub** is the shared library (Java 17 + Scala 2.13 Maven monorepo). Its `RabbitMQ` module provides `PublisherWrapper`, `MessageEnvelope`, `MessageProperties` and `DeliveryStatus`.
- **crmintelligence**, **ziaagents** and **ziahub** are clients of utilhub. A breaking change to a utilhub API means migrating call sites in all three. crmintelligence alone has about 110 `PublisherWrapper.publish` calls, including Java callers and aliases such as `val publisherWrapper = PublisherWrapper`.
- Clients pick up a utilhub build through `UTILHUB_VERSION` in `build/maven.properties` (seen in ziahub), which points at a build.zohocorp.com URL for a branch or milestone.

## Known MRs (2026-11)

| Repo | MR | Branch | Topic |
|---|---|---|---|
| utilhub | !95 | `delay-handling` → `master` | RabbitMQ delay handling, `MessageEnvelope` / `DeliveryStatus` API |
| crmintelligence | !80 | `delay-handling` | Client migration to the new publish API |

## Mapping a link to a checkout

`https://repository.zohocorpcloud.in/<portal>/<group…>/<repo>#/mergerequest/<N>`: find the row whose web link matches everything before `#`, `cd` into its local checkout, and run `python3 ~/.claude/skills/zrepo-review/scripts/zrepo.py context --mr <N>`. If no row matches, look for a local clone under `/Users/akash-21652/Projects/` whose `git remote get-url origin` matches. If there is none, ask the user where it is, then add a row here.
