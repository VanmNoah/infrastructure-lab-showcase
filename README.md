# Infrastructure Lab

**Linux infrastructure, containerisation, automated delivery and monitoring**

A personal engineering project that hosts a public portfolio on an existing Linux environment. The objective was to introduce a repeatable application release process without interrupting existing services or adding a hosting subscription.

[Live engineering portfolio](https://noah.vmco.be/)

## Architecture

```mermaid
flowchart LR
    Visitor --> Edge[DNS and HTTPS proxy]
    Edge --> Proxy[Reverse proxy]
    Proxy --> App[Application container]
    Source[Git repository] --> CI[Automated quality checks]
    CI --> Release[Approved revision]
    Release --> Deploy[Pull based deployment]
    Deploy --> Candidate[Candidate smoke test]
    Candidate --> App
    App -. recovery target .-> Previous[Previous container]
    Services[Existing services] --> Monitor[Service monitoring]
    App --> Monitor
    Monitor --> Alerts[Notifications]
```

This is a simplified conceptual view of a single host deployment. It omits network addresses, port mappings and operational access details.

## Engineering decisions

| Requirement | Approach |
| --- | --- |
| Preserve existing services | Separate container workload |
| Deliver repeatable releases | GitHub Actions and locked dependencies |
| Validate before deployment | Type checking, browser tests and container smoke tests |
| Restrict deployment access | Pull based releases using read only credentials |
| Observe availability | Service checks, host metrics and alerts |
| Prepare for recovery | Previous application container and local backup procedures |

## Technology

Ubuntu, systemd, Bash, Docker, Nginx, DNS, HTTPS, GitHub Actions, Uptime Kuma and Netdata.

## Evidence

| Check | Observed result |
| --- | --- |
| Desktop and mobile browser tests | 42 of 42 passed |
| Production dependency audit | No known vulnerabilities reported |
| Public endpoint checks | 7 of 7 expected responses |
| Sampled running services | 4 of 4 active |
| Failed systemd units | None listed |

These results describe the production acceptance check on 30 November 2026, not continuous uptime or a formal security audit. See [validation evidence](docs/validation.md).

## Reproducible example

The example checks HTTP status codes and selected security headers for a portfolio deployment. It only sends read requests and changes no server configuration.

```bash
bash examples/verify-portfolio.sh https://noah.vmco.be
bash tests/verify-portfolio-fixtures.sh
```

The fixture tests use simulated responses and do not contact production.

## Scope

This is a personal learning project. I directed the project requirements, administered the host, configured services and verified the results. The source of the hosted application and detailed operational configuration remain private.

The system is not highly available. Failure triggered rollback and a full restore exercise are still to be demonstrated. Local backups are not protection against the loss of the entire host.
