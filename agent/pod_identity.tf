resource "aws_eks_pod_identity_association" "env0_agent" {
  cluster_name    = var.cluster_name
  namespace       = var.agent_namespace
  service_account = var.service_account_name
  role_arn        = aws_iam_role.env0_agent.arn
}
