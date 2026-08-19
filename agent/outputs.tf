output "env0_agent_role_arn" {
  description = "IAM role ARN the env0 agent's jobs assume via Pod Identity."
  value       = aws_iam_role.env0_agent.arn
}

output "service_account_name" {
  description = "ServiceAccount the env0 deployment pods run as."
  value       = kubernetes_service_account.env0_deploy.metadata[0].name
}
