/**
 * Service Module - Outputs
 * 
 * Values that are exported from the module for use by consumers.
 */

output "task_definition_arn" {
  description = "ARN of the ECS task definition"
  value       = aws_ecs_task_definition.service.arn
}

output "task_definition_family" {
  description = "Family name of the ECS task definition"
  value       = aws_ecs_task_definition.service.family
}

output "task_definition_revision" {
  description = "Revision number of the ECS task definition"
  value       = aws_ecs_task_definition.service.revision
}

output "task_role_arn" {
  description = "ARN of the IAM role used by the task"
  value       = aws_iam_role.task.arn
}

output "task_role_name" {
  description = "Name of the IAM role used by the task"
  value       = aws_iam_role.task.name
}

output "task_execution_role_arn" {
  description = "ARN of the IAM role used for task execution"
  value       = aws_iam_role.task_execution.arn
}

output "task_execution_role_name" {
  description = "Name of the IAM role used for task execution"
  value       = aws_iam_role.task_execution.name
}

output "security_group_id" {
  description = "ID of the security group for the service"
  value       = aws_security_group.service.id
}

output "security_group_arn" {
  description = "ARN of the security group for the service"
  value       = aws_security_group.service.arn
}

output "log_group_name" {
  description = "Name of the CloudWatch Log Group"
  value       = aws_cloudwatch_log_group.service.name
}

output "log_group_arn" {
  description = "ARN of the CloudWatch Log Group"
  value       = aws_cloudwatch_log_group.service.arn
}

output "container_port" {
  description = "Port on which the container listens"
  value       = var.container_port
}

output "service_name" {
  description = "Name of the service"
  value       = var.service_name
}

