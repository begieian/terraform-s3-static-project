# Static Website on AWS: S3 + CloudFront with Terraform

A static website served from a **private S3 bucket** through **CloudFront**, provisioned entirely with Terraform. State is stored remotely in S3 with native locking.

Live demo: [your CloudFront URL, or "taken down to avoid costs"]

## Architecture

```
Browser --HTTPS--> CloudFront (edge cache) --signed request (OAC)--> Private S3 bucket
```

- The S3 bucket blocks all public access. CloudFront is the only way in.
- **Origin Access Control (OAC)** lets CloudFront sign its requests, and the bucket policy trusts only this one distribution.
- HTTP is redirected to HTTPS, and a security-headers policy is attached.
- S3's built-in "static website hosting" is deliberately not used, since it needs a public bucket and only supports HTTP.

## What this project shows

- Terraform split by purpose: `versions`, `backend`, `providers`, `variables`, `locals`, `s3`, `cloudfront`, `outputs`
- Remote state in S3 with native locking (`use_lockfile`), no DynamoDB needed
- Partial backend configuration, so account details stay out of the repo
- Validated input variables
- `for_each` + `fileset` to upload every file in `site/` automatically, with correct content types
- Least-privilege bucket policy, HTTPS-only access, encryption and versioning
- `default_tags` on every resource

## Project structure

```
.
├── versions.tf        # Terraform and provider version constraints
├── backend.tf         # remote state (bucket/region supplied via backend.hcl)
├── providers.tf       # AWS provider + default tags
├── variables.tf       # inputs with validation
├── terraform.tfvars   # input values
├── locals.tf          # naming, tags, file list, MIME types
├── s3.tf              # bucket, security settings, policy, uploads
├── cloudfront.tf      # OAC, distribution, error pages
├── outputs.tf         # site URL, bucket, distribution ID
└── site/              # website files
```

## Prerequisites

- AWS account and credentials configured (`aws sts get-caller-identity` works)
- AWS CLI v2
- Terraform 1.11 or newer

## Deploy

1. Create the state bucket once (versioned, encrypted, private):
   ```bash
   REGION=ap-southeast-1
   ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
   STATE_BUCKET="tfstate-${ACCOUNT_ID}-${REGION}"

   aws s3api create-bucket --bucket "$STATE_BUCKET" --region "$REGION" \
     --create-bucket-configuration LocationConstraint="$REGION"
   aws s3api put-bucket-versioning --bucket "$STATE_BUCKET" \
     --versioning-configuration Status=Enabled
   aws s3api put-public-access-block --bucket "$STATE_BUCKET" \
     --public-access-block-configuration \
     BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
   ```
2. Create `backend.hcl` (git-ignored) with your bucket name:
   ```hcl
   bucket = "tfstate-<account-id>-ap-southeast-1"
   region = "ap-southeast-1"
   ```
3. Initialize and apply:
   ```bash
   terraform init -backend-config=backend.hcl
   terraform validate
   terraform plan -out=tfplan
   terraform apply tfplan
   ```
4. Open the `site_url` output.

## Update the site

```bash
terraform apply
aws cloudfront create-invalidation \
  --distribution-id "$(terraform output -raw distribution_id)" --paths '/*'
```
The invalidation clears CloudFront's cache so changes appear immediately.

## Destroy

```bash
terraform destroy
```

## Lessons learned

- **Private bucket + 403s:** CloudFront has no list permission, so S3 returns 403 (not 404) for missing files. The distribution maps both 403 and 404 to a custom 404 page.
- **Default root object:** without `default_root_object = "index.html"`, the bare URL returns AccessDenied.
- **Versioned buckets:** `aws s3 rm --recursive` only adds delete markers. Deleting a versioned bucket means deleting every version, which is why `force_destroy = true` is set for this learning project.
- **Typo** Always double check or triple check for the typo.

## Cost

A low-traffic site costs cents per month. I destroy the stack when I'm not using it.