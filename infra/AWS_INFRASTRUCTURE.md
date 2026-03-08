# OverCast AWS Infrastructure

Deployed: 2026-03-08 | Region: ap-south-1 (Mumbai) | Optimized for AWS Free Tier

## Architecture

```
Internet
   │
   ▼ (HTTP:80)
┌──────────────────────────────────────────────────────────┐
│  VPC: vpc-0fffc803ccc2f13b7  (10.0.0.0/16)              │
│                                                           │
│  ┌──────────────── Public Subnets ─────────────────────┐ │
│  │  subnet-0b602570737460599  10.0.1.0/24  (1a)        │ │
│  │  subnet-06a17e88651ba2086  10.0.2.0/24  (1b)        │ │
│  │                                                      │ │
│  │  [ALB: overcast-alb]                                 │ │
│  │     ├── /*     → overcast-web (Fargate, port 3000)   │ │
│  │     └── /api/* → overcast-backend (Fargate, 8080)    │ │
│  └──────────────────────────────────────────────────────┘ │
│                         │                                 │
│  ┌──────────────── Private DB Subnets ─────────────────┐ │
│  │  subnet-00abf98e65a55ac70  10.0.20.0/24  (1a)       │ │
│  │  subnet-0fc7bbae7750e3006  10.0.21.0/24  (1b)       │ │
│  │                                                      │ │
│  │  [RDS PostgreSQL]    [ElastiCache Redis]             │ │
│  │  No internet access. Inbound from App SG only.       │ │
│  └──────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────┘
```

## All Resources

### VPC & Networking

| Resource | ID | Details |
|----------|----|---------|
| VPC | `vpc-0fffc803ccc2f13b7` | 10.0.0.0/16, DNS support + hostnames enabled |
| Internet Gateway | `igw-068872443297c8fe4` | Attached to VPC |
| Public Subnet 1a | `subnet-0b602570737460599` | 10.0.1.0/24, ap-south-1a, auto-assign public IP |
| Public Subnet 1b | `subnet-06a17e88651ba2086` | 10.0.2.0/24, ap-south-1b, auto-assign public IP |
| Private DB Subnet 1a | `subnet-00abf98e65a55ac70` | 10.0.20.0/24, ap-south-1a |
| Private DB Subnet 1b | `subnet-0fc7bbae7750e3006` | 10.0.21.0/24, ap-south-1b |
| Public Route Table | `rtb-06436da47171ee591` | 0.0.0.0/0 → IGW |
| Private Route Table | `rtb-0a2dd932837945fb7` | Local only, no internet |

### Security Groups

| Name | ID | Inbound Rules |
|------|----|---------------|
| overcast-alb-sg | `sg-08a5ac45160b69c97` | TCP 80 from 0.0.0.0/0 |
| overcast-app-sg | `sg-089b804ccac843d2b` | TCP 8080 from ALB SG, TCP 3000 from ALB SG |
| overcast-db-sg | `sg-0c481a0f706305570` | TCP 5432 from App SG, TCP 6379 from App SG |

### Load Balancer

| Resource | Value |
|----------|-------|
| ALB Name | `overcast-alb` |
| ALB ARN | `arn:aws:elasticloadbalancing:ap-south-1:879989086224:loadbalancer/app/overcast-alb/b9cc7a972f454f94` |
| ALB DNS | `overcast-alb-1077553034.ap-south-1.elb.amazonaws.com` |
| Listener | HTTP:80 |
| Backend Target Group | `overcast-backend-tg` — port 8080, health check `/api/health`, sticky sessions enabled |
| Web Target Group | `overcast-web-tg` — port 3000, health check `/` |
| Routing Rule | `/api/*` → backend TG (priority 10), default → web TG |

### ECS (Fargate)

| Resource | Value |
|----------|-------|
| Cluster | `overcast-cluster` |
| Backend Service | `overcast-backend` — 1 task, Fargate, public subnets, assignPublicIp=ENABLED |
| Web Service | `overcast-web` — 1 task, Fargate, public subnets, assignPublicIp=ENABLED |
| Backend Task Def | `overcast-backend:1` — 0.5 vCPU, 1GB RAM |
| Web Task Def | `overcast-web:1` — 0.5 vCPU, 1GB RAM |

### ECR Repositories

| Repository | URI |
|------------|-----|
| overcast-backend | `879989086224.dkr.ecr.ap-south-1.amazonaws.com/overcast-backend` |
| overcast-web | `879989086224.dkr.ecr.ap-south-1.amazonaws.com/overcast-web` |

### Database

| Resource | Value |
|----------|-------|
| RDS Instance | `overcast-db` |
| Engine | PostgreSQL 16 |
| Instance Class | db.t4g.micro (free tier) |
| Storage | 20GB gp2 |
| Endpoint | `overcast-db.cfc8auim0oed.ap-south-1.rds.amazonaws.com:5432` |
| Database Name | `overcast` |
| Username | `overcast` |
| Subnet Group | `overcast-db-subnets` (private subnets) |
| Publicly Accessible | No |

### Cache

| Resource | Value |
|----------|-------|
| ElastiCache Cluster | `overcast-redis` |
| Engine | Redis 7.1 |
| Node Type | cache.t3.micro (free tier) |
| Endpoint | `overcast-redis.xharfa.0001.aps1.cache.amazonaws.com:6379` |
| Subnet Group | `overcast-redis-subnets` (private subnets) |

### Secrets Manager

| Secret Name | ARN | Content |
|-------------|-----|---------|
| overcast/database-url | `arn:aws:secretsmanager:ap-south-1:879989086224:secret:overcast/database-url-uqcmk2` | PostgreSQL connection string |
| overcast/redis-url | `arn:aws:secretsmanager:ap-south-1:879989086224:secret:overcast/redis-url-6NBSrc` | Redis endpoint:port |
| overcast/admin-api-key | `arn:aws:secretsmanager:ap-south-1:879989086224:secret:overcast/admin-api-key-pkBrcR` | 32-char hex key |

### IAM Roles

| Role | ARN | Policies |
|------|-----|----------|
| overcast-ecs-execution-role | `arn:aws:iam::879989086224:role/overcast-ecs-execution-role` | AmazonECSTaskExecutionRolePolicy + SecretsManagerRead (inline) |
| overcast-ecs-task-role | `arn:aws:iam::879989086224:role/overcast-ecs-task-role` | None (minimal) |

### CloudWatch Log Groups

| Log Group |
|-----------|
| `/ecs/overcast-backend` |
| `/ecs/overcast-web` |

## Deploying Updates

### Manual deploy

```bash
# Login to ECR
aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin 879989086224.dkr.ecr.ap-south-1.amazonaws.com

# Build and push (MUST use --platform linux/amd64 on Apple Silicon)
docker build --platform linux/amd64 -t 879989086224.dkr.ecr.ap-south-1.amazonaws.com/overcast-backend:latest .
docker push 879989086224.dkr.ecr.ap-south-1.amazonaws.com/overcast-backend:latest

docker build --platform linux/amd64 -t 879989086224.dkr.ecr.ap-south-1.amazonaws.com/overcast-web:latest web/
docker push 879989086224.dkr.ecr.ap-south-1.amazonaws.com/overcast-web:latest

# Force new deployment
aws ecs update-service --cluster overcast-cluster --service overcast-backend --force-new-deployment
aws ecs update-service --cluster overcast-cluster --service overcast-web --force-new-deployment
```

### CI/CD (GitHub Actions)

The workflow at `.github/workflows/deploy.yml` auto-deploys on push to `main`. Required GitHub secrets:

| Secret | Value |
|--------|-------|
| `AWS_ACCESS_KEY_ID` | IAM access key |
| `AWS_SECRET_ACCESS_KEY` | IAM secret key |
| `AWS_REGION` | `ap-south-1` |
| `ECR_REGISTRY` | `879989086224.dkr.ecr.ap-south-1.amazonaws.com` |
| `NEXT_PUBLIC_FIREBASE_API_KEY` | Firebase config |
| `NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN` | Firebase config |
| `NEXT_PUBLIC_FIREBASE_PROJECT_ID` | Firebase config |
| `NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET` | Firebase config |
| `NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID` | Firebase config |
| `NEXT_PUBLIC_FIREBASE_APP_ID` | Firebase config |

## Cost Estimate (Monthly)

| Resource | Cost | Notes |
|----------|------|-------|
| RDS db.t4g.micro | $0 | Free tier (750 hrs/mo, 12 months) |
| ElastiCache cache.t3.micro | $0 | Free tier (750 hrs/mo, 12 months) |
| ALB | $0 | Free tier (750 hrs + 15 LCUs, 12 months) |
| Fargate (2 × 0.5vCPU/1GB) | ~$15-30 | Partial free tier credit |
| ECR | $0 | Under 500MB free |
| Secrets Manager | ~$1.20 | $0.40/secret/mo × 3 |
| **Total** | **~$16-31/mo** | |

## Teardown

To delete all resources (in reverse order):

```bash
# ECS services and cluster
aws ecs update-service --cluster overcast-cluster --service overcast-backend --desired-count 0
aws ecs update-service --cluster overcast-cluster --service overcast-web --desired-count 0
aws ecs delete-service --cluster overcast-cluster --service overcast-backend --force
aws ecs delete-service --cluster overcast-cluster --service overcast-web --force
aws ecs delete-cluster --cluster overcast-cluster

# ALB
aws elbv2 delete-load-balancer --load-balancer-arn arn:aws:elasticloadbalancing:ap-south-1:879989086224:loadbalancer/app/overcast-alb/b9cc7a972f454f94
aws elbv2 delete-target-group --target-group-arn arn:aws:elasticloadbalancing:ap-south-1:879989086224:targetgroup/overcast-backend-tg/7fd51cb1f2e6128b
aws elbv2 delete-target-group --target-group-arn arn:aws:elasticloadbalancing:ap-south-1:879989086224:targetgroup/overcast-web-tg/613dd9d04e90ee0a

# Databases
aws rds delete-db-instance --db-instance-identifier overcast-db --skip-final-snapshot
aws elasticache delete-cache-cluster --cache-cluster-id overcast-redis

# ECR
aws ecr delete-repository --repository-name overcast-backend --force
aws ecr delete-repository --repository-name overcast-web --force

# Secrets
aws secretsmanager delete-secret --secret-id overcast/database-url --force-delete-without-recovery
aws secretsmanager delete-secret --secret-id overcast/redis-url --force-delete-without-recovery
aws secretsmanager delete-secret --secret-id overcast/admin-api-key --force-delete-without-recovery

# IAM
aws iam delete-role-policy --role-name overcast-ecs-execution-role --policy-name SecretsManagerRead
aws iam detach-role-policy --role-name overcast-ecs-execution-role --policy-arn arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy
aws iam delete-role --role-name overcast-ecs-execution-role
aws iam delete-role --role-name overcast-ecs-task-role

# CloudWatch
aws logs delete-log-group --log-group-name /ecs/overcast-backend
aws logs delete-log-group --log-group-name /ecs/overcast-web

# VPC (security groups, subnets, route tables, IGW, VPC)
aws ec2 delete-security-group --group-id sg-0c481a0f706305570
aws ec2 delete-security-group --group-id sg-089b804ccac843d2b
aws ec2 delete-security-group --group-id sg-08a5ac45160b69c97
aws ec2 delete-subnet --subnet-id subnet-0b602570737460599
aws ec2 delete-subnet --subnet-id subnet-06a17e88651ba2086
aws ec2 delete-subnet --subnet-id subnet-00abf98e65a55ac70
aws ec2 delete-subnet --subnet-id subnet-0fc7bbae7750e3006
aws ec2 delete-route-table --route-table-id rtb-06436da47171ee591
aws ec2 delete-route-table --route-table-id rtb-0a2dd932837945fb7
aws ec2 detach-internet-gateway --internet-gateway-id igw-068872443297c8fe4 --vpc-id vpc-0fffc803ccc2f13b7
aws ec2 delete-internet-gateway --internet-gateway-id igw-068872443297c8fe4
aws ec2 delete-vpc --vpc-id vpc-0fffc803ccc2f13b7
```
