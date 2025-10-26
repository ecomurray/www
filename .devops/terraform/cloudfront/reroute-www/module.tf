variable "domain" {
  type = string
}

output "qualified_arn" {
  value = aws_lambda_function.main.qualified_arn
}
