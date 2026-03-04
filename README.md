# Terraform AWS Infrastructure

A progression of Terraform configurations demonstrating infrastructure-as-code best practices on AWS, from flat hardcoded resources to modular, auto-scaling deployments.

Each project deploys the same core architecture (VPC, EC2 instances, Application Load Balancer) with increasing abstraction and production readiness.

---

## Projects

### tf-easy

Flat, single-directory configuration with hardcoded values.

**What it provisions:**
- VPC with 2 public subnets across 2 AZs (ap-south-1)
- Internet Gateway and route tables
- EC2 instances running a Dockerized hostname app
- Application Load Balancer with health checks

**Purpose:** Baseline. Straightforward to read, zero abstraction, good starting point for understanding the resource graph.

---

### tf-dynamic

Same architecture as tf-easy, refactored to use input variables and `count` for dynamic resource creation.

**Changes from tf-easy:**
- All hardcoded values extracted to `variables.tf`
- Subnet and instance counts driven by variables
- Resource names use `var.project_name` for reusability

**Purpose:** Demonstrates parameterization. The same configuration can target different environments by changing variable values.

---

### tf-right

Modular architecture. The flat configuration is split into reusable child modules.

**Module structure:**
```
tf-right/
  modules/
    network/    # VPC, subnets, IGW, route tables
    compute/    # Security groups, EC2, ALB, target group
```

**Purpose:** Demonstrates module composition. Each module has defined inputs and outputs, making the root configuration a clean orchestration layer.

---

### tf-bonus

Extends tf-right with production-grade compute features.

**Added capabilities:**
- Auto Scaling Group replacing standalone EC2 instances
- Launch Template for instance configuration
- Target tracking scaling policy (CPU at 50%)
- SNS topic and email subscription for CloudWatch alarms

**Purpose:** Demonstrates a realistic production pattern: the compute module now handles its own scaling and alerting without the root configuration changing its interface.

---

## Prerequisites

- Terraform >= 1.0
- AWS CLI configured with appropriate credentials
- An AWS account with permissions to create VPC, EC2, ALB, and IAM resources

---

## Usage

Each project is self-contained. Navigate into the desired directory and run:

```bash
cd tf-easy   # or tf-dynamic, tf-right, tf-bonus

terraform init
terraform plan
terraform apply
```

For projects with required variables (no defaults), create a `terraform.tfvars` file:

```hcl
aws_region   = "ap-south-1"
project_name = "my-project"
ami_id       = "ami-02b8269d5e85954ef"
```

To destroy all resources:

```bash
terraform destroy
```

---

## Architecture Overview

```
Internet
   |
   v
[ALB :80]
   |
   +-- [EC2 / ASG] -- subnet-1 (AZ-a)
   |
   +-- [EC2 / ASG] -- subnet-2 (AZ-b)
          |
        [VPC]
```

All instances run `adongy/hostname-docker`, a lightweight container that returns the hostname of the responding instance, making load balancing behavior visible.

---

## Key Concepts Demonstrated

| Concept | tf-easy | tf-dynamic | tf-right | tf-bonus |
|---|---|---|---|---|
| Flat structure | yes | yes | | |
| Input variables | | yes | yes | yes |
| Modules | | | yes | yes |
| Count / dynamic resources | | yes | yes | yes |
| Auto Scaling Group | | | | yes |
| CloudWatch / SNS alerting | | | | yes |
