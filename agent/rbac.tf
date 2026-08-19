# Own the namespace here (applied before Helm); drop --create-namespace from the helm install or it errors.
resource "kubernetes_namespace_v1" "agent" {
  metadata {
    name = var.agent_namespace
  }

  # Goldilocks stamps these keys post-create; ignore only them to avoid perpetual drift.
  lifecycle {
    ignore_changes = [
      metadata[0].annotations["goldilocks.fairwinds.com/vpa-resource-policy"],
      metadata[0].labels["goldilocks.fairwinds.com/vpa-update-mode"],
    ]
  }
}

# No IRSA role-arn annotation (Pod Identity delivers the role). depends_on the namespace: it's referenced only by string var.
resource "kubernetes_service_account" "env0_deploy" {
  metadata {
    name      = var.service_account_name
    namespace = var.agent_namespace
  }

  depends_on = [kubernetes_namespace_v1.agent]
}

# cluster-admin (not namespaced): jobs CREATE namespaces, a cluster-scoped op. Broad blast radius; tighten before prod.
resource "kubernetes_cluster_role_binding" "env0_deploy_admin" {
  metadata {
    name = "env0-deploy-cluster-admin"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "cluster-admin"
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.env0_deploy.metadata[0].name
    namespace = var.agent_namespace
  }

  depends_on = [kubernetes_namespace_v1.agent]
}
