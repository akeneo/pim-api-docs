resource "google_storage_bucket" "front" {
  name     = "${local.context}-${var.project_id}-front"
  location = "EU"

  project       = var.project_id
  force_destroy = true

  website {
    main_page_suffix = "index.html"
  }
}

# No bucket ACL for allUsers: files are public through the default object ACL, but nobody can list the bucket.
resource "google_storage_default_object_access_control" "front_read_only" {
  bucket = google_storage_bucket.front.name
  role   = "READER"
  entity = "allUsers"
}
