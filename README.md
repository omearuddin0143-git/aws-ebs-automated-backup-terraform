# Automated AWS EBS Snapshot Backup & Retention System (Terraform + AWS DLM)

An automated, zero-code disaster recovery and backup compliance solution built on AWS using **Terraform** and **AWS Data Lifecycle Manager (DLM)**.

## Problem Statement

Manually taking EBS volume snapshots or maintaining custom cron/Lambda backup scripts introduces human error, missed backups, and unnecessary storage costs from uncleaned old snapshots.

## Solution & Architecture

This project provisions a fully automated, tag-driven backup lifecycle on AWS using **Infrastructure as Code (Terraform)**:

- **Amazon EBS (`gp3`):** Provisions an 8 GB production storage volume tagged with `Backup = Daily`.
- **AWS Data Lifecycle Manager (DLM):** Automatically captures point-in-time snapshots every 24 hours at `02:00 UTC` and deletes backups older than 7 days.
- **AWS IAM:** Creates a least-privilege service role (`dlm-ebs-lifecycle-role`) attached to `AWSDataLifecycleManagerServiceRole` so DLM can manage snapshots securely.
- **Terraform (HCL):** Deploys, updates, and destroys the entire stack reproducibly with zero Python or Bash scripts.

## Deployment & Verification Screenshots

### 1. Terraform Infrastructure Deployment

![Terraform Deployment](image.png)
![Terraform Apply](image-1.png)

### 2. EBS Volume & Tag-Based Targeting (`Backup = Daily`)

![EBS Volume](image-2.png)
![EBS Tags](image-3.png)

### 3. Enabled AWS DLM Backup & Retention Policy

![DLM Policy](image-4.png)
![DLM Schedule](image-5.png)

### 4. Least-Privilege IAM Service Role

![IAM Role](image-6.png)

## How to Deploy

```bash
terraform init
terraform plan
terraform apply -auto-approve
```

## Cleanup

```bash
terraform destroy -auto-approve
```
