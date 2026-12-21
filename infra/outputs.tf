output "instance_id" {
  description = "EC2 instance id. The public address stays out of this output."
  value       = aws_instance.shop.id
}

output "addresses" {
  description = "Where the shop and the KI demo will be."
  value       = ["https://${var.hostname}", "https://${var.demo_hostname}", "https://${var.intro_hostname}"]
}

output "github_subject" {
  description = "The only GitHub job AWS accepts. Compare it when a deploy fails with AccessDenied."
  value       = local.github_subject
}

# Open each once per browser while preview_gate is on: tofu output -json preview_links
output "preview_links" {
  value     = [for host in [var.hostname, var.demo_hostname, var.intro_hostname] : "https://${host}/?zugang=${random_password.preview.result}"]
  sensitive = true
}
