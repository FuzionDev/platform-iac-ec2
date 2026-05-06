# Split ECS and EC2 Branches Implementation Plan

> **For Codex:** REQUIRED RELATED SKILL: Use executing-plans to implement this plan task-by-task.

**Goal:** Split the combined Terraspace scaffold into two independent branches: one for ECS/Fargate deployments and one for EC2/Ubuntu deployments.

**Architecture:** Each branch is a standalone Terraspace project with shared project scaffold, one stack, layered tfvars, and only the modules needed by that stack. Large stack files are refactored into smaller Terraform modules so the stack entrypoint mainly wires infrastructure components together.

**Tech Stack:** Terraspace, Terraform AWS provider, Terraform random provider, AWS VPC/ECS/ECR/ELB/IAM/CloudWatch/Secrets Manager/RDS/EC2/Route53.

---

### Task 1: Preserve Current Combined Scaffold

**Files:**
- No repo file changes required.

**Step 1: Capture current file list**

Run: `rg --files`
Expected: Combined ECS and EC2 scaffold files are visible.

**Step 2: Copy current generated scaffold to a temporary source directory**

Run: `rsync -a --exclude .git ./ <tmp>/source/`
Expected: Temporary source has all generated files for branch assembly.

### Task 2: Build ECS-Only Modular Layout

**Files:**
- Create/modify under temporary ECS assembly directory.

**Step 1: Keep common Terraspace files**

Copy `Gemfile`, `Terrafile`, `config/app.rb`, `config/terraform/provider.tf`, and docs relevant to ECS.

**Step 2: Keep ECS stack/tfvars**

Copy `app/stacks/ecs_app` and `config/stacks/ecs_app`.

**Step 3: Refactor modules**

Split ECS infrastructure into:
- `network`
- `managed_secrets`
- `ecr_repositories`
- `ecs_cluster`
- `ecs_iam`
- `log_groups`
- `target_groups`
- `alb`
- `ecs_services`
- `rds_database`
- `route53_alias`

**Step 4: Verify ECS assembly**

Run: `terraform fmt -check -recursive`
Run: temporary `terraform init -backend=false && terraform validate`
Expected: both pass.

### Task 3: Create ECS Branch

**Files:**
- Branch content only.

**Step 1: Create branch from main**

Run: `git switch main && git switch -c codex/ecs-platform-infra`
Expected: branch exists from `main`.

**Step 2: Copy ECS assembly into branch**

Copy ECS-only files into repo.

**Step 3: Verify ECS branch**

Run: `terraform fmt -check -recursive`
Run: temporary `terraform init -backend=false && terraform validate`
Expected: both pass.

### Task 4: Build EC2-Only Modular Layout

**Files:**
- Create/modify under temporary EC2 assembly directory.

**Step 1: Keep common Terraspace files**

Copy `Gemfile`, `Terrafile`, `config/app.rb`, `config/terraform/provider.tf`, and docs relevant to EC2.

**Step 2: Keep EC2 stack/tfvars**

Copy `app/stacks/ec2_app` and `config/stacks/ec2_app`.

**Step 3: Refactor modules**

Split EC2 infrastructure into:
- `network`
- `ec2_instance`
- `instance_target_group`
- `alb`
- `route53_alias`

**Step 4: Verify EC2 assembly**

Run: `terraform fmt -check -recursive`
Run: temporary `terraform init -backend=false && terraform validate`
Expected: both pass.

### Task 5: Create EC2 Branch

**Files:**
- Branch content only.

**Step 1: Create branch from main**

Run: `git switch main && git switch -c codex/ec2-platform-infra`
Expected: branch exists from `main`.

**Step 2: Copy EC2 assembly into branch**

Copy EC2-only files into repo.

**Step 3: Verify EC2 branch**

Run: `terraform fmt -check -recursive`
Run: temporary `terraform init -backend=false && terraform validate`
Expected: both pass.
