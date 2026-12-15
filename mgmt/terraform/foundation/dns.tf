# ==========================================================
# 🌐 Cloud DNS Authoritative Zones & Production Records
# ==========================================================

# Ensure Cloud DNS API is enabled
resource "google_project_service" "dns_api" {
  project            = var.project_id
  service            = "dns.googleapis.com"
  disable_on_destroy = false
}

# ----------------------------------------------------------
# 1. Authoritative Zone: brain.cs.ait.ac.th
# ----------------------------------------------------------
resource "google_dns_managed_zone" "brainlab_zone" {
  name        = "ait-brainlab"
  dns_name    = "brain.cs.ait.ac.th."
  description = "AIT Brainlab domain"
  visibility  = "public"

  lifecycle {
    prevent_destroy = true
  }

  depends_on = [google_project_service.dns_api]
}

# Live A Records in brain.cs.ait.ac.th
locals {
  brainlab_records = {
    "ml"                = { name = "ml.brain.cs.ait.ac.th.", ip = "192.41.170.105", ttl = 300 }
    "wildcard_ml"       = { name = "*.ml.brain.cs.ait.ac.th.", ip = "192.41.170.105", ttl = 300 }
    "mlflow_ml"         = { name = "mlflow.ml.brain.cs.ait.ac.th.", ip = "192.41.170.105", ttl = 300 }
    "traefik_ml"        = { name = "traefik.ml.brain.cs.ait.ac.th.", ip = "192.41.170.105", ttl = 300 }
    "dlms"              = { name = "dlms.brain.cs.ait.ac.th.", ip = "192.41.170.39", ttl = 300 }
    "wildcard_dlms"     = { name = "*.dlms.brain.cs.ait.ac.th.", ip = "192.41.170.39", ttl = 300 }
    "dlms_stg"          = { name = "dlms-stg.brain.cs.ait.ac.th.", ip = "192.41.170.39", ttl = 300 }
    "wildcard_dlms_stg" = { name = "*.dlms-stg.brain.cs.ait.ac.th.", ip = "192.41.170.39", ttl = 300 }
    "print"             = { name = "print.brain.cs.ait.ac.th.", ip = "192.41.170.39", ttl = 300 }
    "example"           = { name = "example.brain.cs.ait.ac.th.", ip = "192.41.170.39", ttl = 300 }
  }
}

resource "google_dns_record_set" "brainlab_a_records" {
  for_each = local.brainlab_records

  name         = each.value.name
  managed_zone = google_dns_managed_zone.brainlab_zone.name
  type         = "A"
  ttl          = each.value.ttl
  rrdatas      = [each.value.ip]
}

# ----------------------------------------------------------
# 2. Authoritative Zone: dpi.ait.ac.th
# ----------------------------------------------------------
resource "google_dns_managed_zone" "dpi_zone" {
  name        = "dpi-center"
  dns_name    = "dpi.ait.ac.th."
  description = "DPI center domain"
  visibility  = "public"

  dnssec_config {
    state = "off"
  }

  lifecycle {
    prevent_destroy = true
  }

  depends_on = [google_project_service.dns_api]
}

# DPI MX Record
resource "google_dns_record_set" "dpi_mx" {
  name         = "dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "MX"
  ttl          = 216000
  rrdatas = [
    "10 mx1.improvmx.com.",
    "20 mx2.improvmx.com."
  ]
}

# DPI TXT (SPF) Record
resource "google_dns_record_set" "dpi_txt" {
  name         = "dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "TXT"
  ttl          = 216000
  rrdatas = [
    "\"v=spf1 include:spf.improvmx.com ~all\""
  ]
}

# brainlab AWS Sandbox Subdelegation (NS)
resource "google_dns_record_set" "dpi_sandbox_a_ns" {
  name         = "sandbox-a.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "NS"
  ttl          = 300
  rrdatas = [
    "ns-369.awsdns-46.com.",
    "ns-985.awsdns-59.net.",
    "ns-1212.awsdns-23.org.",
    "ns-2013.awsdns-59.co.uk."
  ]
}

# dpiops AWS Sandbox Subdelegation (NS)
resource "google_dns_record_set" "dpiops_mosip_obs_ns" {
  name         = "mosip-obs.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "NS"
  ttl          = 300
  rrdatas = [
    "ns-158.awsdns-19.com.",
    "ns-2036.awsdns-62.co.uk.",
    "ns-1261.awsdns-29.org.",
    "ns-662.awsdns-18.net."
  ]
}

# DPI `base` Subdelegation (NS)
resource "google_dns_record_set" "dpi_base_ns" {
  name         = "base.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "NS"
  ttl          = 300
  rrdatas = [
    "ns-cloud-e1.googledomains.com.",
    "ns-cloud-e2.googledomains.com.",
    "ns-cloud-e3.googledomains.com.",
    "ns-cloud-e4.googledomains.com."
  ]
}

# DPI `ait-vc` Subdelegation (NS)
resource "google_dns_record_set" "dpi_ait_vc_ns" {
  name         = "ait-vc.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "NS"
  ttl          = 300
  rrdatas = [
    "ns-cloud-d1.googledomains.com.",
    "ns-cloud-d2.googledomains.com.",
    "ns-cloud-d3.googledomains.com.",
    "ns-cloud-d4.googledomains.com."
  ]
}

# DPI `dpi-demo` Subdelegation (NS)
resource "google_dns_record_set" "dpi_demo_ns" {
  name         = "dpi-demo.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "NS"
  ttl          = 300
  rrdatas = [
    "ns-cloud-e1.googledomains.com.",
    "ns-cloud-e2.googledomains.com.",
    "ns-cloud-e3.googledomains.com.",
    "ns-cloud-e4.googledomains.com."
  ]
}

# DPI `sbk-hackathon-v1` Subdelegation (NS)
resource "google_dns_record_set" "dpi_sbk_hackathon_v1_ns" {
  name         = "sbk-hackathon-v1.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "NS"
  ttl          = 300
  rrdatas = [
    "ns-56.awsdns-07.com.",
    "ns-1814.awsdns-34.co.uk.",
    "ns-1193.awsdns-21.org.",
    "ns-610.awsdns-12.net."
  ]
}

# DPI `face-pad` Subdelegation (NS)
resource "google_dns_record_set" "dpi_face_pad_ns" {
  name         = "face-pad.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "NS"
  ttl          = 300
  rrdatas = [
    "ns-cloud-e1.googledomains.com.",
    "ns-cloud-e2.googledomains.com.",
    "ns-cloud-e3.googledomains.com.",
    "ns-cloud-e4.googledomains.com."
  ]
}

# DPI `ai-mosip` Subdelegation (NS)
resource "google_dns_record_set" "dpi_ai_mosip_ns" {
  name         = "ai-mosip.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "NS"
  ttl          = 300
  rrdatas = [
    "ns-cloud-b1.googledomains.com.",
    "ns-cloud-b2.googledomains.com.",
    "ns-cloud-b3.googledomains.com.",
    "ns-cloud-b4.googledomains.com."
  ]
}

# DPI `sandbox` Subdelegation (NS)
resource "google_dns_record_set" "dpi_sandbox_ns" {
  name         = "sandbox.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "NS"
  ttl          = 300
  rrdatas = [
    "ns-cloud-c1.googledomains.com.",
    "ns-cloud-c2.googledomains.com.",
    "ns-cloud-c3.googledomains.com.",
    "ns-cloud-c4.googledomains.com.",
  ]
}

# DPI `ait-itserv` Subdelegation (NS)
resource "google_dns_record_set" "dpi_ait_itserv_ns" {
  name         = "ait-itserv.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "NS"
  ttl          = 300
  rrdatas = [
    "ns-cloud-c1.googledomains.com.",
    "ns-cloud-c2.googledomains.com.",
    "ns-cloud-c3.googledomains.com.",
    "ns-cloud-c4.googledomains.com.",
  ]
}

# Observation Cluster Subdelegation: obs.dpi.ait.ac.th (NS)
# Awaiting zone creation in dedicated observation GCP project.
# Replace placeholders with the 4 nameservers provided by the observation project's Cloud DNS.
resource "google_dns_record_set" "obs_dpi_ns" {
  name         = "obs.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "NS"
  ttl          = 300
  rrdatas = [
    "ns-cloud-c1.googledomains.com.",
    "ns-cloud-c2.googledomains.com.",
    "ns-cloud-c3.googledomains.com.",
    "ns-cloud-c4.googledomains.com."
  ]
}

# DPI Web Server (A Record)
resource "google_dns_record_set" "dpi_www" {
  name         = "www.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "A"
  ttl          = 216000
  rrdatas      = ["192.168.1.10"]
}

# DPI netbird Server (CNAME Record)
resource "google_dns_record_set" "dpi_netbird" {
  name         = "netbird.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "CNAME"
  ttl          = 300
  rrdatas      = ["netbird.base.dpi.ait.ac.th."]
}

# DPI Rancher Server (CNAME Record)
resource "google_dns_record_set" "dpi_rancher" {
  name         = "rancher.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "CNAME"
  ttl          = 300
  rrdatas      = ["rancher.base.dpi.ait.ac.th."]
}


# DPI AI4 Server (CNAME Record)
resource "google_dns_record_set" "dpi_ai4" {
  name         = "ai4.dpi.ait.ac.th."
  managed_zone = google_dns_managed_zone.dpi_zone.name
  type         = "A"
  ttl          = 300
  rrdatas      = ["50.6.42.0"]
}
