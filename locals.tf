data "aws_caller_identity" "current" {}

locals {
  name_prefix = "${var.project_name}-${var.environment}"

  # Account ID in the name makes it globally unique without a random suffix,
  # and the name stays stable across runs.
  bucket_name = "${local.name_prefix}-${data.aws_caller_identity.current.account_id}"

  s3_origin_id = "s3-${local.bucket_name}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }

  # Files that editors and operating systems create on their own;
  # they should never be published.
  ignored_files = ["Thumbs.db", "desktop.ini", ".DS_Store"]

  # Every file under the site directory (recursively). Add a file or folder
  # and the next apply uploads it automatically.
  site_files = toset([
    for f in fileset("${path.module}/${var.site_directory}", "**") : f
    if !contains(local.ignored_files, basename(f))
  ])

  # Extension -> Content-Type, so browsers render files instead of downloading them.
  mime_types = {
    ".html"        = "text/html; charset=utf-8"
    ".htm"         = "text/html; charset=utf-8"
    ".css"         = "text/css; charset=utf-8"
    ".js"          = "text/javascript; charset=utf-8"
    ".json"        = "application/json; charset=utf-8"
    ".txt"         = "text/plain; charset=utf-8"
    ".xml"         = "application/xml; charset=utf-8"
    ".svg"         = "image/svg+xml"
    ".png"         = "image/png"
    ".jpg"         = "image/jpeg"
    ".jpeg"        = "image/jpeg"
    ".gif"         = "image/gif"
    ".webp"        = "image/webp"
    ".ico"         = "image/x-icon"
    ".woff"        = "font/woff"
    ".woff2"       = "font/woff2"
    ".ttf"         = "font/ttf"
    ".mp4"         = "video/mp4"
    ".webmanifest" = "application/manifest+json"
  }
}