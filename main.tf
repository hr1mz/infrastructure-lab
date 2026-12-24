terraform {
  required_version = ">= 1.5"
}
variable "port" {
  type    = number
  default = 18080
  validation {
    condition     = var.port >= 1024 && var.port <= 65535 && floor(var.port) == var.port
    error_message = "Use an unprivileged TCP port."
  }
}
resource "terraform_data" "deployment" {
  input = var.port
  triggers_replace = [var.port, filesha256("deploy.yml"), filesha256("app.py"), filesha256("compose.yaml"), filesha256("Dockerfile"), filesha256("default.conf"), filesha256("requirements.txt")]
  provisioner "local-exec" {
    command     = "ansible-playbook deploy.yml"
    environment = { PORT = tostring(var.port) }
  }
}
