output "instance_id" {
  value = aws_instance.ubuntu.id
}

output "instance_private_ip" {
  value = aws_instance.ubuntu.private_ip
}

output "instance_public_ip" {
  value = aws_eip.ubuntu.public_ip
}

output "ssh_command" {
  value = "ssh -i <your-key>.pem ubuntu@${aws_eip.ubuntu.public_ip}"
}

output "ssm_command" {
  value = "aws ssm start-session --target ${aws_instance.ubuntu.id}"
}

output "sample_app_url" {
  value = "http://${aws_eip.ubuntu.public_ip}"
}

output "dashboard_url" {
  value = "https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}"
}

output "sns_subscription_note" {
  value = "Check your email (${var.alert_email}) and confirm the SNS subscription from AWS Notifications."
}

output "github_actions_role_arn" {
  value = aws_iam_role.github_actions.arn
}
