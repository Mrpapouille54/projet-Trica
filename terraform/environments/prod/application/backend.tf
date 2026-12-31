terraform {
  backend "s3" {
    bucket       = "heh-tfstate-prod-gguillery"
    key          = "application/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
