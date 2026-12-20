# Demo: watching the pipeline block an insecure change

This walkthrough shows the pipeline doing its job. You open a pull request that adds a deliberately insecure S3 bucket and a risky line of Python, watch the checks fail, then close the pull request without merging.

Screenshots of the failed run and the Security tab make good additions to this page.

## 1. Create a branch

```bash
git checkout -b demo/insecure-change
```

## 2. Add an insecure bucket

Create `terraform/insecure_demo.tf`:

```hcl
# DELIBERATELY INSECURE - for demonstrating the pipeline only. Never merge.
resource "aws_s3_bucket" "insecure_demo" {
  bucket = "insecure-demo-bucket-example"
}

resource "aws_s3_bucket_public_access_block" "insecure_demo" {
  bucket                  = aws_s3_bucket.insecure_demo.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
```

## 3. Add risky Python

Add these lines to the end of `app/app.py`:

```python
import subprocess


def run(cmd):
    return subprocess.run(cmd, shell=True)  # shell injection risk
```

## 4. Push and open a pull request

```bash
git add -A
git commit -m "Demo: deliberately insecure change"
git push -u origin demo/insecure-change
```

Open a pull request on GitHub from `demo/insecure-change` into `main`.

## 5. What you should see

- **Checkov** fails. The new bucket has public access allowed and no encryption, versioning, logging or lifecycle rules.
- **Bandit** fails with B602 (`subprocess` call with `shell=True`).
- The container build and Trivy scan are skipped, because they depend on Bandit passing.
- The findings appear under the repository's **Security > Code scanning** tab.

## 6. Clean up

Close the pull request without merging, then delete the branch:

```bash
git checkout main
git branch -D demo/insecure-change
git push origin --delete demo/insecure-change
```
