provider "aws" {
  region = var.region
}

# Cluster endpoint + CA for the kubernetes provider (eks:DescribeCluster via the operator's admin creds).
data "aws_eks_cluster" "this" {
  name = var.cluster_name
}

# Applied by hand with an admin kubeconfig, so it uses exec auth (aws eks get-token) — not the workload root's in-cluster style.
# kubernetes v3: exec is a nested block (exec { ... }), not = {...}.
provider "kubernetes" {
  host                   = data.aws_eks_cluster.this.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args = [
      "eks",
      "get-token",
      "--cluster-name",
      var.cluster_name,
      "--region",
      var.region,
    ]
  }
}
