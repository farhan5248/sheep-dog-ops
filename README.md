# Sheep Dog Ops

CI/CD infrastructure for the sheep-dog ecosystem. Provides reusable GitHub Actions workflows that the other repos call for snapshot builds, releases, and deployments. Also includes a custom Maven plugin for managing Xtext project releases where the standard Maven release plugin doesn't work.

## Layout

```
sheep-dog-ops/
├── infra/                         shared infrastructure, one set per ecosystem
│   ├── eks/                       EKS cluster setup/teardown scripts
│   ├── grafana/                   Darmok observability Helm chart (#252, #277)
│   ├── minikube/                  minikube cluster setup/teardown scripts
│   ├── nexus/                     Nexus Helm values, PV, mkcert CA, post-install config
│   └── ubuntu/                    Ubuntu host provisioning helpers
├── sheep-dog/                     app — the deployable sheep-dog stack (umbrella Helm chart + deploy scripts)
└── sheep-dog-mgmt-maven-plugin/   standalone tool — Xtext release coordination
```

Rules the shape expresses:
- **App folders** at the top level (one per deployable application; `sheep-dog/` today, `tamarian/` to follow).
- **`infra/`** is the single bucket for shared infrastructure, with product-named subfolders. Not split by cicd-vs-ops — Nexus and Grafana each serve both concerns.
- **Standalone tools** stay at the top level.

## Projects

| Project | Description |
|---------|-------------|
| sheep-dog-mgmt-maven-plugin | Management Maven plugin for release coordination |

## Build Order

Runs after sheep-dog-svc and before sheep-dog-cli: ops deploys the svc images, and cli's integration tests call those services. Cross-repo order: core → ide → svc → ops → cli (see sheep-dog-specs/site/tools/tools-overview.md).

```
sheep-dog-mgmt-maven-plugin
  -> sheep-dog
```

## Reusable Workflows

The `.github/workflows/` directory contains reusable workflows called by the other repos:

| Workflow | Purpose |
|----------|---------|
| snapshot-maven.yml | Deploy Maven snapshot artifacts to Nexus (`mvn deploy`, namespace `int`) |
| release-maven.yml | Run `sheep-dog-mgmt-maven-plugin:release` to tag and publish a release to Nexus |
| merge.yml | Merge automation between branches |
| setup-namespace.yml / teardown-namespace.yml | Create or remove a Kubernetes namespace for the stack |
| smoke-test.yml | Run the smoke tests against a deployed host |
| setup-cluster.yml / teardown-cluster.yml | Create or remove the EKS cluster |

`deploy-to-eks.yml` (the full EKS lifecycle) and the repo's own `sheep-dog-ops-snapshot.yml` / `sheep-dog-ops-release.yml` are run directly, not called.

## Build Command

Run `scripts/install.sh` in the `sheep-dog-mgmt-maven-plugin` directory.
