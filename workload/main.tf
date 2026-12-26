terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.35"
    }
  }
}
variable "context" { type = string }
provider "kubernetes" {
  config_path    = pathexpand("~/.kube/config")
  config_context = var.context
}
# Kubernetes namespace
resource "kubernetes_namespace" "app_namespace" {
  metadata {
    name = "hello-app"
  }

}

# ConfigMap for HTML content
resource "kubernetes_config_map" "html_config" {
  metadata {
    name      = "html-config"
    namespace = kubernetes_namespace.app_namespace.metadata[0].name
  }

  data = {
    "index.html" = <<-EOT
      <!DOCTYPE html>
      <html lang="en">
      <head>
          <meta charset="UTF-8">
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <title>Welcome to EKS</title>
          <style>
              body {
                  font-family: Arial, sans-serif;
                  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                  display: flex;
                  justify-content: center;
                  align-items: center;
                  height: 100vh;
                  margin: 0;
                  color: white;
              }
              .container {
                  text-align: center;
                  background: rgba(255, 255, 255, 0.1);
                  padding: 40px;
                  border-radius: 15px;
                  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
                  backdrop-filter: blur(10px);
              }
              h1 {
                  font-size: 3em;
                  margin-bottom: 20px;
                  text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.5);
              }
              p {
                  font-size: 1.2em;
                  margin-bottom: 30px;
              }
              .info {
                  background: rgba(255, 255, 255, 0.2);
                  padding: 20px;
                  border-radius: 10px;
                  margin-top: 20px;
              }
          </style>
      </head>
      <body>
          <div class="container">
              <h1>Hello, Welcome to EKS!</h1>
              <p>🚀 Your EKS cluster is running successfully!</p>
              <div class="info">
                  <p><strong>Cluster:</strong> ${var.context}</p>
                  <p><strong>Kubernetes Version:</strong> 1.35</p>
                  <p><strong>Node Group:</strong> workers</p>
                  <p><strong>Instance Type:</strong> Managed EC2 nodes</p>
              </div>
          </div>
      </body>
      </html>
    EOT
  }


}

# Deployment for the web application
resource "kubernetes_deployment" "hello_app" {
  metadata {
    name      = "hello-app"
    namespace = kubernetes_namespace.app_namespace.metadata[0].name
    labels = {
      app = "hello-app"
    }
  }

  spec {
    replicas = 2

    selector {
      match_labels = {
        app = "hello-app"
      }
    }

    template {
      metadata {
        labels = {
          app = "hello-app"
        }
      }

      spec {
        container {
          name  = "nginx"
          image = "nginx:1.28-alpine"
          port {
            container_port = 80
          }

          volume_mount {
            name       = "html-content"
            mount_path = "/usr/share/nginx/html"
          }

          resources {
            limits = {
              cpu    = "200m"
              memory = "256Mi"
            }
            requests = {
              cpu    = "100m"
              memory = "128Mi"
            }
          }
        }

        volume {
          name = "html-content"
          config_map {
            name = kubernetes_config_map.html_config.metadata[0].name
          }
        }
      }
    }
  }

  depends_on = [kubernetes_config_map.html_config]
}

# Service to expose the application
resource "kubernetes_service" "hello_app_service" {
  metadata {
    name      = "hello-app-service"
    namespace = kubernetes_namespace.app_namespace.metadata[0].name
  }

  spec {
    selector = {
      app = "hello-app"
    }

    port {
      port        = 80
      target_port = 80
      protocol    = "TCP"
    }

    type = "LoadBalancer"
  }

  depends_on = [kubernetes_deployment.hello_app]
}

# Output the LoadBalancer URL
output "application_url" {
  description = "URL to access the hello application"
  value       = "http://${kubernetes_service.hello_app_service.status.0.load_balancer.0.ingress.0.hostname}"
  depends_on  = [kubernetes_service.hello_app_service]
}
