terraform {
  backend "s3" {
    # "bucket" and "region" are deliberately NOT set here (partial configuration).
    # They come from backend.hcl, which you create by hand and .gitignore keeps
    # out of the repo, so your AWS account ID never gets published.
    #
    #   terraform init -backend-config=backend.hcl
    #
    # Backend blocks cannot use variables or locals, only literal values.
    key          = "static-site/dev/terraform.tfstate"
    encrypt      = true
    use_lockfile = true # S3 native locking, no DynamoDB table needed
  }
}