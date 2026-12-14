# Load Balancer Security Group
resource "aws_security_group" "alb" {
  name        = "telco-dev-alb-sg"
  description = "Security group for the application load balancer"
  vpc_id      = aws_vpc.main.id

  ingress = []
  egress  = []

  tags = {
    Name = "telco-dev-alb-sg"
    Tier = "Public"
  }
}

# Application Security Group
resource "aws_security_group" "app" {
  name        = "telco-dev-app-sg"
  description = "Security group for application workloads"
  vpc_id      = aws_vpc.main.id

  ingress = []
  egress  = []

  tags = {
    Name = "telco-dev-app-sg"
    Tier = "Application"
  }
}

# Database Security Group
resource "aws_security_group" "database" {
  name        = "telco-dev-database-sg"
  description = "Security group for PostgreSQL database workloads"
  vpc_id      = aws_vpc.main.id

  ingress = []
  egress  = []

  tags = {
    Name = "telco-dev-database-sg"
    Tier = "Database"
  }
}
# Allow HTTPS traffic from the internet to the Load Balancer
resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTPS traffic from the internet"

  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
  cidr_ipv4   = "0.0.0.0/0"
}

# Allow Load Balancer to communicate with the Application
resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Allow traffic to application workloads"
  referenced_security_group_id = aws_security_group.app.id

  ip_protocol = "tcp"
  from_port   = 8080
  to_port     = 8080
}

# Allow traffic from Load Balancer to Application
resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  description                  = "Allow application traffic from load balancer"
  referenced_security_group_id = aws_security_group.alb.id

  ip_protocol = "tcp"
  from_port   = 8080
  to_port     = 8080
}

# Allow Application to communicate with PostgreSQL
resource "aws_vpc_security_group_egress_rule" "app_to_database" {
  security_group_id            = aws_security_group.app.id
  description                  = "Allow PostgreSQL traffic to database"
  referenced_security_group_id = aws_security_group.database.id

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432
}

# Allow PostgreSQL traffic only from Application
resource "aws_vpc_security_group_ingress_rule" "database_from_app" {
  security_group_id = aws_security_group.database.id
  description       = "Allow PostgreSQL traffic from application"

  referenced_security_group_id = aws_security_group.app.id

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432
}