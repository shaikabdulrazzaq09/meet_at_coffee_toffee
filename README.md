# 3-Tier Web Application Architecture on AWS

This Terraform project deploys a highly available 3-tier web application architecture on AWS with:
- **Web Tier**: Apache Tomcat servers in public subnets across 2 AZs with Application Load Balancer
- **Application Tier**: Java application servers in private subnets across 2 AZs with internal ALB
- **Database Tier**: RDS PostgreSQL in private subnets with Multi-AZ support
- **Bastion Host**: Secure access to private resources

## Architecture Components


## 🏗️ Architecture

```
                    INTERNET
                        │
            ┌───────────┴────────────┐
            ▼                        ▼
    ┌──────────────┐         ┌──────────────┐
    │     ALB      │         │   NLB (NEW)  │
    │  (Layer 7)   │         │  (Layer 4)   │
    │ Path routing │         │ High perf    │
    └──────┬───────┘         └──────┬───────┘
           │                        │
           └────────────┬───────────┘
                        ▼
               ┌─────────────────┐
               │   WEB TIER      │
               │ Apache Tomcat 9 │
               │  Public Subnets │
               └────────┬────────┘
                        │
                        ▼
               ┌─────────────────┐
               │   APP TIER      │
               │ Java Application│
               │ Private Subnets │
               └────────┬────────┘
                        │
                        ▼
               ┌─────────────────┐
               │ DATABASE TIER   │
               │  PostgreSQL 15  │
               │ Private Subnets │
               └─────────────────┘
```


### Network Infrastructure
- VPC with CIDR 10.0.0.0/16
- 6 subnets across 2 Availability Zones:
  - 2 Public subnets (Web Tier)
  - 2 Private subnets (Application Tier)
  - 2 Private subnets (Database Tier)
- Internet Gateway
- NAT Gateway for private subnet internet access
- Route tables with proper associations

### Web Tier (Public)
- Auto Scaling Group (2-5 instances)
- Launch Template with Apache Tomcat
- Application Load Balancer (Internet-facing)
- Target Group for health checks
- Security Group (HTTP, HTTPS, SSH)

### Application Tier (Private)
- Auto Scaling Group (2-5 instances)
- Launch Template with Java runtime
- Internal Application Load Balancer
- Target Group for health checks
- Security Group (custom app port, ICMP)

### Database Tier (Private)
- RDS PostgreSQL instance
- Multi-AZ deployment option
- DB Subnet Group
- Security Group (PostgreSQL port 5432)
- Automated backups

### Bastion Host
- Single EC2 instance in public subnet
- Secure SSH access to private resources
- Security Group (SSH from your IP only)

## Prerequisites

1. **AWS Account** with appropriate IAM permissions
2. **Terraform** >= 1.0
3. **AWS CLI** configured with credentials
4. **SSH Key Pair** for EC2 access

## Usage

### 1. Clone or extract the project

```bash
cd meet_at_coffee_toffee
```

### 2. Configure variables

Copy the example variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your values:

```hcl
project_name        = "meet-at-coffee-toffee-webapp"
aws_region          = "us-west-2"
vpc_cidr            = "10.0.0.0/16"
availability_zones  = ["us-west-2a", "us-west-2b"]
ssh_key_name        = "Reach_out_Razzaq_for_this"
my_ip               = "Reach_out_Razzaq_for_this/32"  # Your public IP for bastion access
db_username         = "admin"
db_password         = "Reach_out_Razzaq_for_this!"  # Change this!
```

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Review the plan

```bash
terraform plan
```

### 5. Deploy the infrastructure

```bash
terraform apply
```

Type `yes` when prompted.

### 6. Access your application

After deployment completes, Terraform will output:
- Web ALB DNS name (public access)
- Bastion host public IP
- Database endpoint

Access the web application:
```
http://<web_alb_dns_name>
```

### 7. SSH to private instances via Bastion

```bash
# Add your SSH key to the agent
ssh-add /path/to/your-key.pem

# SSH to bastion with agent forwarding
ssh -A ec2-user@<bastion_public_ip>

# From bastion, SSH to app server
ssh ec2-user@<app_server_private_ip>
```

## Module Structure

```
.
├── main.tf                      # Root module configuration
├── variables.tf                 # Root module variables
├── outputs.tf                   # Root module outputs
├── terraform.tfvars.example     # Example variable values
├── README.md                    # This file
└── modules/
    ├── vpc/                     # VPC, subnets, gateways, route tables
    ├── security_groups/         # All security groups
    ├── web_tier/                # Web tier ASG, ALB, launch template
    ├── app_tier/                # App tier ASG, ALB, launch template
    ├── database_tier/           # RDS PostgreSQL
    └── bastion/                 # Bastion host EC2
```

## Customization

### Instance Types
Edit `variables.tf` to change instance types:
- Web tier: `web_instance_type` (default: t2.micro)
- App tier: `app_instance_type` (default: t2.micro)
- Database: `db_instance_class` (default: db.t3.micro)

### Auto Scaling
Adjust in respective module variables:
- Min/max/desired capacity
- Scaling policies and thresholds

### Database Configuration
- Engine version
- Storage size and type
- Backup retention
- Multi-AZ deployment

## Cost Considerations

This architecture uses:
- 2-5 EC2 instances (web tier)
- 2-5 EC2 instances (app tier)
- 1 EC2 instance (bastion)
- 2 Application Load Balancers
- 1 NAT Gateway
- 1 RDS PostgreSQL instance
- Data transfer costs

**Estimated cost**: $100-200/month (varies with usage and region)

## Security Best Practices

✅ Private subnets for app and database tiers
✅ Security groups with least privilege
✅ Bastion host for secure access
✅ No direct SSH to app servers
✅ Database in isolated subnet
✅ Secrets in AWS Secrets Manager (recommended)
✅ SSL/TLS for load balancers (add certificates)

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

Type `yes` when prompted.

**Important**: This will delete all resources including databases. Ensure you have backups if needed.

## Troubleshooting

### Issue: Cannot SSH to bastion
- Verify your IP in `my_ip` variable is correct
- Check security group rules
- Ensure key pair is correct

### Issue: Web page not loading
- Check if instances are healthy in target group
- Verify security group rules allow HTTP/HTTPS
- Check ASG launched instances successfully

### Issue: App servers cannot connect to database
- Verify security group rules allow PostgreSQL (5432)
- Check RDS is in available state
- Verify DB subnet group configuration

## Support

For issues or questions:
1. Check AWS CloudWatch logs
2. Review Terraform state: `terraform show`
3. Validate configuration: `terraform validate`

## License

This project is open source and available under the MIT License.
