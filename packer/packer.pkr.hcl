packer {
  required_plugins {
    yandex = {
      version = "~> 1"
      source  = "github.com/hashicorp/yandex"
    }
    ansible = {
      version = "~> 1"
      source  = "github.com/hashicorp/ansible"
    }
  }
}

variable "folder_id" {
  type    = string
  default = "${env("YC_FOLDER_ID")}"
}

variable "subnet_id" {
  type    = string
  default = "${env("YC_SUBNET_ID")}"
}

variable "yc_token" {
  type    = string
  default = "${env("YC_TOKEN")}"
}

source "yandex" "ubuntu-flask" {
  folder_id           = var.folder_id
  subnet_id           = var.subnet_id
  zone                = "ru-central1-a"
  token               = var.yc_token
  source_image_family = "ubuntu-2204-lts"
  image_name          = "ubuntu-flask-app-{{timestamp}}"
  image_family        = "ubuntu-flask-app"
  image_description   = "Ubuntu with Flask, Nginx, PostgreSQL"
  use_ipv4_nat        = true
  ssh_username        = "ubuntu"
  
  disk_type           = "network-hdd"
  disk_size_gb        = 20
}

build {
  sources = ["source.yandex.ubuntu-flask"]

  provisioner "ansible" {
    playbook_file   = "../site.yml"
    extra_arguments = [
      "-vvv"
    ]
    ansible_env_vars = [
      "ANSIBLE_HOST_KEY_CHECKING=False",
      "ANSIBLE_SSH_RETRIES=5"
    ]
    user = "ubuntu"
  }
}
