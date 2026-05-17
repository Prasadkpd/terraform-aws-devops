moved {
  from = aws_iam_role.eks_cluster_role
  to   = aws_iam_role.cluster
}

moved {
  from = aws_iam_role_policy_attachment.eks_cluster_role_policy_attachment
  to   = aws_iam_role_policy_attachment.cluster
}

moved {
  from = aws_iam_role.eks_node_group_role
  to   = aws_iam_role.node_group
}

moved {
  from = aws_iam_role_policy_attachment.eks_node_group_role_policy_attachment
  to   = aws_iam_role_policy_attachment.node_group
}
