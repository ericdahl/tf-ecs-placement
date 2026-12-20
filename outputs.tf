output "ecs1_public_ip" {
  value = aws_instance.ecs1.public_ip
}

output "ecs2_public_ip" {
  value = aws_instance.ecs2.public_ip
}

output "ecs3_public_ip" {
  value = aws_instance.ecs3.public_ip
}

output "ecs_special_1_public_ip" {
  value = aws_instance.ecs_special_1.public_ip
}

output "alb" {
  value = aws_alb.default.dns_name
}
