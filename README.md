# Secure AWS DevSecOps Pipeline

![DevSecOps pipeline](https://github.com/YOUR_GITHUB_USERNAME/secure-aws-devsecops-pipeline/actions/workflows/security-pipeline.yml/badge.svg)

A security-first reference project: AWS infrastructure written in Terraform, a containerized Python service, and a GitHub Actions pipeline that **blocks a merge** when it finds leaked secrets, insecure infrastructure, risky code, or vulnerable packages.

I built this to show how I approach DevSecOps: security checks run automatically on every change, findings land in one place (the GitHub **Security** tab), and every exception is written down with a reason.

---

## What the pipeline does

```mermaid
flowchart LR
    A[Push or pull request] --> B[Secrets scan<br/>gitleaks]
    A --> C[Terraform<br/>fmt + validate]
    A --> D[IaC scan<br/>Checkov]
    A --> E[Python SAST<br/>Bandit]
    B --> F[Build container]
    E --> F
    F --> G[Image scan<br/>Trivy]
    G --> H[SBOM<br/>CycloneDX]
    D --> S[(GitHub Security tab)]
    E --> S
    G --> S
```

| Stage | Tool | Catches | Fails the build when |
|---|---|---|---|
| Secrets | gitleaks | API keys, tokens, passwords in code **or git history** | Any secret is found |
| Terraform | `terraform fmt` / `validate` | Syntax errors, unformatted code | Code is invalid or unformatted |
| Infrastructure as Code | Checkov | Public buckets, missing encryption, over-broad IAM, Dockerfile and workflow issues | Any check fails without a documented skip |
| Application code | Bandit | Insecure Python (shell injection, `debug=True`, weak crypto) | Medium or higher severity |
| Container | Trivy | Known CVEs in the OS and Python packages | A **fixable** critical or high CVE |
| Supply chain | Trivy SBOM + Dependabot | Records exactly what shipped; opens PRs for outdated actions, packages and base images | n/a |

The pipeline also re-scans weekly, so newly published CVEs are caught even when the code hasn't changed.

## What the Terraform builds

Everything is defined in [`terraform/`](terraform/). The pipeline only validates and scans it, so **no AWS account is needed** and nothing costs money.

- **Encryption everywhere:** a customer-managed KMS key with automatic rotation encrypts both S3 buckets, CloudTrail, its CloudWatch log group, and the alert SNS topic.
- **Locked-down S3:** public access blocked, ACLs disabled, versioning on, HTTPS-only bucket policies, access logging, and lifecycle rules.
- **Audit trail:** a multi-region CloudTrail with log-file integrity validation, plus S3 data events on the application bucket.
- **Detections:** CloudWatch metric filters and alarms, modelled on the CIS AWS Foundations Benchmark, alert on:
  - root account use
  - console sign-in without MFA
  - spikes in denied API calls
  - CloudTrail being changed or stopped
  - IAM policy changes
  - KMS keys being disabled or scheduled for deletion
- **Least privilege:** the application role can only read and write one prefix of one bucket and can use the KMS key only through S3.

## Container hardening

The [`Dockerfile`](app/Dockerfile) runs as a dedicated non-root user with no login shell, uses a slim base image, has no build tools or package caches, and includes a health check written in Python so no extra packages are installed. The app adds security headers (CSP, HSTS, `X-Frame-Options`, and others) to every response.

## Documented exceptions

Every suppressed finding has an inline reason next to the code. I don't use blanket skips.

| Check | Where | Why it's skipped |
|---|---|---|
| CKV_AWS_18 (access logging) | Log bucket | It *is* the access-log bucket; logging it to itself would loop |
| CKV_AWS_144 (cross-region replication) | Both buckets | Out of scope for a single-region demo |
| CKV2_AWS_62 (event notifications) | Both buckets | Nothing consumes object events here |
| CKV_AWS_109 / 111 / 356 | KMS key policy | In a *key* policy, `"*"` means "this key"; AWS requires it. These checks target identity policies |

## See it catch something

[`docs/demo-catching-misconfigurations.md`](docs/demo-catching-misconfigurations.md) walks through opening a pull request with a deliberately insecure change and watching the pipeline block it.

## Run the checks locally

```bash
pip install checkov bandit
checkov -d . --framework terraform,dockerfile,github_actions --compact
bandit -r app -ll
cd terraform && terraform fmt -check && terraform init -backend=false && terraform validate
docker build -t secure-pipeline-demo app && trivy image secure-pipeline-demo
```

## What I'd add next

- **Pin every GitHub Action to a full commit SHA.** In March 2026, attackers force-pushed most `aquasecurity/trivy-action` version tags to credential-stealing code (GHSA-69fq-xp46-6x23). Tags can move; SHAs can't. This repo already uses a post-incident release, and Dependabot keeps actions current.
- **Deploy with GitHub OIDC** to assume a short-lived AWS role, so no long-lived access keys are stored anywhere.
- **Remote Terraform state** in an encrypted, versioned S3 bucket with locking, plus `terraform plan` output posted on pull requests.
- **Sign images and SBOMs** with Sigstore cosign, and verify signatures before deployment.
- **Runtime detection:** enable GuardDuty and Security Hub and route findings to the same SNS topic.

## Repository layout

```
.github/
  workflows/security-pipeline.yml   # the pipeline
  dependabot.yml                    # automatic dependency updates
app/                                # Flask service + hardened Dockerfile
terraform/                          # AWS infrastructure (KMS, S3, CloudTrail, IAM, alarms)
docs/                               # walkthrough of the pipeline catching an issue
```

## About me

I'm Brian Cook, a DevOps and site reliability engineer with 10+ years running production Linux and AWS environments, now focused on DevSecOps and cloud security.
[LinkedIn](https://www.linkedin.com/in/brian-glen-cook)
