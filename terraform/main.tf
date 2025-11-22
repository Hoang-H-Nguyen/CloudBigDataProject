resource "google_compute_network" "vpc" {
  name                    = var.network_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  name          = "${var.network_name}-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.vpc.id
}

resource "google_compute_firewall" "allow_ssh_spark" {
  name    = "allow-ssh-spark"
  network = google_compute_network.vpc.name
  allow {
    protocol = "tcp"
    ports    = ["22", "7077", "8080", "4040", "9870", "18080"]
  }
  source_ranges = ["0.0.0.0/0"] # production: hạn chế IP
}

resource "google_compute_firewall" "allow_spark_internal" {
  name    = "allow-spark-network-internal"
  network = google_compute_network.vpc.name

  allow {
    protocol = "all"
  }

  source_ranges = ["10.0.0.0/8"] 
  
  priority = 1000
}

# master instance
resource "google_compute_instance" "master" {
  name         = "spark-master"
  machine_type = var.machine_type
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "projects/ubuntu-os-cloud/global/images/family/${var.image_family}"
      size  = 50
    }
  }

  network_interface {
    network    = google_compute_network.vpc.name
    subnetwork = google_compute_subnetwork.subnet.name
    access_config {}
  }

  metadata = {
    ssh-keys = var.ssh_pub_key
  }

  tags = ["spark-cluster"]
}

# workers
resource "google_compute_instance" "worker" {
  count        = var.num_workers
  name         = "spark-worker-${count.index + 1}"
  machine_type = var.machine_type
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "projects/ubuntu-os-cloud/global/images/family/${var.image_family}"
      size  = 50
    }
  }

  network_interface {
    network    = google_compute_network.vpc.name
    subnetwork = google_compute_subnetwork.subnet.name
    access_config {}
  }

  metadata = {
    ssh-keys = var.ssh_pub_key
  }

  tags = ["spark-cluster"]
}

# edge node (for spark-submit)
resource "google_compute_instance" "edge" {
  name         = "spark-edge"
  machine_type = var.machine_type
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "projects/ubuntu-os-cloud/global/images/family/${var.image_family}"
      size  = 50
    }
  }

  network_interface {
    network    = google_compute_network.vpc.name
    subnetwork = google_compute_subnetwork.subnet.name
    access_config {}
  }

  metadata = {
    ssh-keys = var.ssh_pub_key
  }
}

