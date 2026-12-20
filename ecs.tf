data "aws_ssm_parameter" "ecs" {
  name = "/aws/service/ecs/optimized-ami/amazon-linux-2023/recommended/image_id"
}

resource "aws_instance" "ecs1" {
  ami                    = data.aws_ssm_parameter.ecs.value
  instance_type          = "t2.small"
  subnet_id              = aws_subnet.subnet1.id
  vpc_security_group_ids = [aws_security_group.default.id]
  key_name               = var.key

  iam_instance_profile = aws_iam_instance_profile.default.name

  user_data = templatefile("templates/ecs-user-data.sh", {})

  tags = {
    Name = "ecs1"
  }
}

resource "aws_instance" "ecs2" {
  ami                    = data.aws_ssm_parameter.ecs.value
  instance_type          = "t2.small"
  subnet_id              = aws_subnet.subnet2.id
  vpc_security_group_ids = [aws_security_group.default.id]
  key_name               = var.key

  iam_instance_profile = aws_iam_instance_profile.default.name

  user_data = templatefile("templates/ecs-user-data.sh", {})

  tags = {
    Name = "ecs2"
  }
}

resource "aws_instance" "ecs3" {
  ami                    = data.aws_ssm_parameter.ecs.value
  instance_type          = "t2.small"
  subnet_id              = aws_subnet.subnet3.id
  vpc_security_group_ids = [aws_security_group.default.id]
  key_name               = var.key

  iam_instance_profile = aws_iam_instance_profile.default.name

  user_data = templatefile("templates/ecs-user-data.sh", {})

  tags = {
    Name = "ecs3"
  }
}

resource "aws_instance" "ecs_special_1" {
  ami                    = data.aws_ssm_parameter.ecs.value
  instance_type          = "t2.small"
  subnet_id              = aws_subnet.subnet3.id
  vpc_security_group_ids = [aws_security_group.default.id]
  key_name               = var.key

  iam_instance_profile = aws_iam_instance_profile.default.name

  user_data = templatefile("templates/ecs-special-user-data.sh", {})

  tags = {
    Name    = "ecs_special_1"
    Special = "true"
  }
}

resource "aws_ecs_cluster" "default" {
  name = var.name
}

resource "aws_ecs_task_definition" "nginx" {
  container_definitions = templatefile("templates/tasks/nginx.json", {})
  family                = "${var.name}-family"
}

resource "aws_ecs_service" "nginx" {
  cluster         = aws_ecs_cluster.default.id
  name            = "${var.name}-nginx"
  task_definition = aws_ecs_task_definition.nginx.arn
  desired_count   = var.service_count

  iam_role = aws_iam_role.ecs_service.name

  ordered_placement_strategy {
    type  = "spread"
    field = "attribute:ecs.availability-zone"
  }

  //  ordered_placement_strategy {
  //    type = "binpack"
  //    field = "memory"
  //  }

  ordered_placement_strategy {
    type  = "spread"
    field = "instanceId"
  }

  //  placement_constraints {
  //    type = "memberOf"
  //    expression = "attribute:Special == true"
  //  }

  load_balancer {
    target_group_arn = aws_alb_target_group.default.arn
    container_name   = "nginx"
    container_port   = 80
  }

}

resource "aws_alb" "default" {
  subnets = [aws_subnet.subnet1.id, aws_subnet.subnet2.id, aws_subnet.subnet3.id]

  security_groups = [aws_security_group.alb.id]
}

resource "aws_alb_listener" "default" {
  default_action {
    target_group_arn = aws_alb_target_group.default.arn
    type             = "forward"
  }
  load_balancer_arn = aws_alb.default.arn
  port              = 80
}

resource "aws_alb_target_group" "default" {
  vpc_id   = aws_vpc.default.id
  port     = 80
  protocol = "HTTP"

  health_check {
    healthy_threshold = 2
  }
}


