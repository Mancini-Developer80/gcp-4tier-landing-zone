resource "google_project_service" "compute_api" {
  project            = var.network_project_id
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

resource "google_compute_network" "lz_vpc" {
  name                    = "vpc-lz-showcase-ew3"
  project                 = var.network_project_id
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  depends_on = [google_project_service.compute_api]
}

resource "google_compute_subnetwork" "showcase_subnet" {
  name                     = "sub-lz-showcase-ew3"
  project                  = var.network_project_id
  region                   = var.region
  network                  = google_compute_network.lz_vpc.id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
}

# Allow SSH (tcp/22) exclusively from Google Cloud Identity-Aware Proxy (IAP)
resource "google_compute_firewall" "allow_iap_ssh" {
  name        = "fw-allow-iap-ssh"
  project     = var.network_project_id
  network     = google_compute_network.lz_vpc.name
  source_ranges = ["35.235.240.0/20"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

# Allow internal traffic within the VPC CIDR range
resource "google_compute_firewall" "allow_internal" {
  name          = "fw-allow-internal-lz"
  project       = var.network_project_id
  network       = google_compute_network.lz_vpc.name
  source_ranges = [var.subnet_cidr]

  allow {
    protocol = "icmp"
  }

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }
}