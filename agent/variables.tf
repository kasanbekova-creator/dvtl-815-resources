variable "cluster_name" {
  description = "Existing EKS cluster the env0 agent's deployment jobs run against."
  type        = string
  default     = "dvtl815-poc"
}

variable "account_id" {
  description = "AWS account ID the cluster and the env0_agent role live in. Used to build the DynamoDB lock-table ARN in iam.tf."
  type        = string
  default     = "355433853014"
}

variable "region" {
  description = "AWS region for the aws provider and for the ARNs (DynamoDB lock table) built in iam.tf."
  type        = string
  default     = "us-west-2"
}

variable "service_account_name" {
  description = "ServiceAccount the deployment jobs run as; bound to the env0_agent role by Pod Identity and to cluster-admin by rbac.tf."
  type        = string
  default     = "env0-deploy"
}

variable "agent_namespace" {
  description = "Namespace the env0 agent and its ServiceAccount run in."
  type        = string
  default     = "env0-agent"
}

variable "state_bucket" {
  description = "S3 bucket holding OpenTofu state. The env0_agent role is scoped to list this bucket and read/write its objects (iam.tf); same bucket as this stack's own backend."
  type        = string
  default     = "natera-dvtl815-github-poc-state"
}

variable "lock_table" {
  description = "DynamoDB table for OpenTofu S3-backend state locking. The env0_agent role is scoped to Get/Put/DeleteItem on this table (iam.tf); same table as this stack's own backend."
  type        = string
  default     = "dvtl815-github-poc-locks"
}
