# AWS Highly Available Web Application Infrastructure using Terraform

## Overview

This project provisions a highly available AWS infrastructure using Terraform. The architecture follows AWS best practices by separating public and private resources across multiple Availability Zones.

The infrastructure includes:

* Custom VPC
* 2 Public Subnets
* 2 Private Subnets
* Internet Gateway
* NAT Gateway
* Public Route Table
* Private Route Table
* Application Load Balancer (ALB)
* Security Groups
* 2 EC2 Instances
* Target Group
* ALB Listener

The entire infrastructure is managed as code using Terraform.

---

# Architecture

```text
Internet
    │
    ▼
Application Load Balancer
(Public Subnets)
    │
    ▼
Target Group
    │
 ┌──┴──┐
 ▼     ▼
EC2-1 EC2-2
(Private Subnets)
```

---

# Infrastructure Components

## VPC

A dedicated Virtual Private Cloud provides network isolation.

Example CIDR:

```text
10.0.0.0/16
```

Features enabled:

* DNS Support
* DNS Hostnames

---

## Public Subnets

Used for internet-facing resources:

* Application Load Balancer
* NAT Gateway

Example:

```text
Public Subnet 1 : 10.0.0.0/24
Public Subnet 2 : 10.0.2.0/24
```

Public subnets:

* Have a route to Internet Gateway
* Automatically assign public IPs

---

## Private Subnets

Used for backend resources:

* EC2 Instances

Example:

```text
Private Subnet 1 : 10.0.3.0/24
Private Subnet 2 : 10.0.4.0/24
```

Private subnets:

* Do not have public IPs
* Access the internet through NAT Gateway

---

## Internet Gateway

Provides internet connectivity for resources in public subnets.

Route:

```text
Destination: 0.0.0.0/0
Target: Internet Gateway
```

---

## NAT Gateway

Allows instances in private subnets to access the internet for:

* Package updates
* Software installation
* External API access

while preventing inbound internet access.

Route:

```text
Destination: 0.0.0.0/0
Target: NAT Gateway
```

---

# Route Tables

## Public Route Table

```text
Destination       Target
10.0.0.0/16       local
0.0.0.0/0         Internet Gateway
```

Associated With:

* Public Subnet 1
* Public Subnet 2

---

## Private Route Table

```text
Destination       Target
10.0.0.0/16       local
0.0.0.0/0         NAT Gateway
```

Associated With:

* Private Subnet 1
* Private Subnet 2

---

# Security Groups

## ALB Security Group

### Inbound

```text
Protocol : TCP
Port     : 80
Source   : 0.0.0.0/0
```

Meaning:

Allow HTTP traffic from anywhere on the internet.

### Outbound

```text
Protocol : TCP
Port     : 80
Destination : EC2 Security Group
```

Meaning:

Allow ALB to communicate with backend web servers.

---

## EC2 Security Group

### Inbound

```text
Protocol : TCP
Port     : 80
Source   : ALB Security Group
```

Meaning:

Only the ALB can access the web servers.

Direct internet access to EC2 instances is blocked.

### Outbound

```text
Protocol : All
Destination : 0.0.0.0/0
```

Meaning:

Allow outbound traffic for updates and package downloads.

---

# Important Terraform Concepts Used

## referenced_security_group_id

Instead of allowing traffic from an IP range, Terraform can allow traffic from another Security Group.

Example:

```hcl
referenced_security_group_id = aws_security_group.alb_sg.id
```

Meaning:

```text
Allow traffic only from resources
that have ALB Security Group attached.
```

Benefits:

* More secure
* Dynamic
* No hardcoded IP addresses

---

## from_port and to_port

Used to define the allowed port range.

Example:

```hcl
from_port = 80
to_port   = 80
```

Meaning:

```text
Allow only port 80
```

Example:

```hcl
from_port = 8000
to_port   = 9000
```

Meaning:

```text
Allow ports 8000 through 9000
```

---

## ip_protocol

Examples:

```hcl
ip_protocol = "tcp"
```

Allow only TCP traffic.

Example:

```hcl
ip_protocol = "-1"
```

Meaning:

```text
All protocols
```

Including:

* TCP
* UDP
* ICMP

---

## cidr_ipv4

Example:

```hcl
cidr_ipv4 = "0.0.0.0/0"
```

Meaning:

```text
Entire IPv4 Internet
```

---

## cidr_ipv6

Example:

```hcl
cidr_ipv6 = "::/0"
```

Meaning:

```text
Entire IPv6 Internet
```

---

# Application Load Balancer

The ALB distributes incoming traffic across multiple EC2 instances.

Benefits:

* High Availability
* Fault Tolerance
* Load Distribution
* Health Checks

Flow:

```text
User
  │
  ▼
ALB
  │
  ▼
Listener
  │
  ▼
Target Group
  │
 ┌──┴──┐
 ▼     ▼
EC2-1 EC2-2
```

---

# Target Group

The Target Group contains backend servers.

Example:

```text
EC2-1
EC2-2
```

The ALB forwards traffic to healthy targets only.

---

# Listener

The Listener waits for requests.

Example:

```text
Port : 80
Protocol : HTTP
```

Action:

```text
Forward
```

Destination:

```text
Target Group
```

---

# Why Use Terraform Instead of AWS Console?

## AWS Console Approach

Resources are created manually.

Problems:

* Repetitive
* Difficult to reproduce
* Prone to human error
* No version control
* Difficult team collaboration

---

## Terraform Approach

Infrastructure is defined as code.

Benefits:

### Version Control

Infrastructure changes can be tracked using Git.

### Reproducibility

Same infrastructure can be deployed repeatedly.

### Automation

Deployment can be integrated with CI/CD.

### Consistency

Avoids manual configuration drift.

### Documentation

Terraform files themselves become documentation.

---

# Project Workflow

```text
Write Terraform Code
        │
        ▼
terraform init
        │
        ▼
terraform validate
        │
        ▼
terraform plan
        │
        ▼
terraform apply
        │
        ▼
Infrastructure Created
```

---

# Terraform Commands Used

## Initialize Project

```bash
terraform init
```

Downloads:

* Providers
* Modules
* Backend configuration

---

## Validate Configuration

```bash
terraform validate
```

Checks Terraform syntax.

---

## View Execution Plan

```bash
terraform plan
```

Shows proposed changes without creating resources.

---

## Create Infrastructure

```bash
terraform apply
```

Creates infrastructure.

---

## Destroy Infrastructure

```bash
terraform destroy
```

Deletes all resources managed by Terraform.

---

# High Availability Features

Implemented:

* Multi-AZ Deployment
* Multiple Public Subnets
* Multiple Private Subnets
* Application Load Balancer
* Multiple EC2 Instances
* Health Checks
* Security Group Isolation

These features help reduce downtime and improve resilience.

---

# Future Enhancements

Possible improvements:

* Auto Scaling Group
* HTTPS using ACM
* Route 53 Domain Integration
* CloudFront
* WAF
* S3 Static Assets
* Monitoring with CloudWatch
* CI/CD Pipeline using GitHub Actions or GitLab CI
* Terraform Remote State in S3

---

# Author

Shankar Ram Suthar

B.Tech Computer Science & Engineering

Project Focus:
AWS Cloud Infrastructure | Terraform | Networking | DevOps

