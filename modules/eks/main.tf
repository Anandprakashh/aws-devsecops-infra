# TODO(M4): implement managed EKS cluster:
#   - aws_eks_cluster with control-plane logging (all types enabled)
#   - OIDC provider + IRSA for service accounts
#   - aws_eks_node_group behind a launch template
#   - documented, tested control-plane upgrade path (mirrors the 24-cluster
#     fleet cadence: validate in a test env, then roll out)
# Intentionally empty in M1 so `terraform validate` and CI stay green.