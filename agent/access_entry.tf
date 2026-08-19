# Grant lives here, not the workload root: creating it there deadlocks plan (the providers need this
# entry to authenticate before they can create it). Applied by hand first with an admin kubeconfig.
# Cluster-wide admin because the workload creates namespaces (a cluster-scoped op).
resource "aws_eks_access_entry" "env0_agent" {
  cluster_name  = var.cluster_name
  principal_arn = aws_iam_role.env0_agent.arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "env0_agent_admin" {
  cluster_name  = var.cluster_name
  principal_arn = aws_iam_role.env0_agent.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [aws_eks_access_entry.env0_agent]
}
