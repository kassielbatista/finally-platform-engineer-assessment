/**
 * Production Environment - Outputs
 */

output "task_definition_arn" {
  description = "ARN of the AI service task definition"
  value       = module.ai_service.task_definition_arn
}

output "task_definition_family" {
  description = "Task definition family name"
  value       = module.ai_service.task_definition_family
}

output "task_role_arn" {
  description = "ARN of the IAM task role"
  value       = module.ai_service.task_role_arn
}

output "task_execution_role_arn" {
  description = "ARN of the IAM task execution role"
  value       = module.ai_service.task_execution_role_arn
}

output "security_group_id" {
  description = "Security group ID for the AI service"
  value       = module.ai_service.security_group_id
}

output "log_group_name" {
  description = "CloudWatch Log Group name"
  value       = module.ai_service.log_group_name
}

output "log_group_arn" {
  description = "CloudWatch Log Group ARN"
  value       = module.ai_service.log_group_arn
}

output "service_name" {
  description = "Name of the deployed service"
  value       = module.ai_service.service_name
}

