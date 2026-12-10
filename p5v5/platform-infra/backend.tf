# Shared state in an S3-compatible bucket, with a lock file so two people can't apply at once.
terraform {
  backend "s3" {
    bucket       = "tofu-state"
    key          = "platform/team-namespaces.tfstate"
    region       = "us-east-1" # required; the lab store ignores it
    use_lockfile = true

    endpoints                   = { s3 = "http://192.0.2.2:8333" }
    use_path_style              = true
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true
  }
}
