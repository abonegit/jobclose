# JobClose – AWS DevOps Project

## Overview

JobClose is an AWS DevOps project focused on automating the deployment and management of a containerised application.

I used Terraform to provision cloud infrastructure, Docker to package the application, Amazon ECS and Fargate to run containers, and GitHub Actions with OIDC to automate deployment securely.

During the project, I worked through challenges involving Terraform state management, IAM permissions, container networking, database connectivity, CI/CD security and production deployment controls. I also introduced and tested additional container hardening measures.

The project demonstrates practical experience in cloud infrastructure automation, security and deployment management.

## Table of Contents

- [Architecture](#architecture)
- [Deployment Evidence](#deployment-evidence)
- [Technology Stack](#technology-stack)
- [Repository Structure](#repository-structure)
- [Infrastructure as Code with Terraform](#infrastructure-as-code-with-terraform)
- [Docker and Container Security](#docker-and-container-security)
- [CI/CD with GitHub Actions](#cicd-with-github-actions)
- [IAM and Security](#iam-and-security)
- [Monitoring and Health Checks](#monitoring-and-health-checks)
- [Local Setup and Reproduction](#local-setup-and-reproduction)
- [Reproducing the AWS Infrastructure](#reproducing-the-aws-infrastructure)
- [Challenges and Solutions](#challenges-and-solutions)
- [Project Status](#project-status)

## Architecture

JobClose runs on AWS using a container-based architecture. Terraform manages the infrastructure, while GitHub Actions automates application builds and deployments.

The main components are:

- **Amazon VPC:** provides the network environment.
- **Public and private subnets:** provide network separation for application-facing and database resources.
- **Application Load Balancer (ALB):** receives incoming application traffic.
- **Amazon ECS with Fargate:** runs the application containers without requiring EC2 instance management.
- **Amazon ECR:** stores Docker images.
- **Amazon RDS for PostgreSQL:** provides the application database in private subnets.
- **AWS Secrets Manager:** securely stores database credentials.
- **Amazon CloudWatch:** collects application and container logs.
- **Amazon S3:** stores Terraform remote state.
- **GitHub Actions:** automates application and infrastructure workflows.
- **GitHub OIDC and AWS IAM:** provide secure authentication and controlled deployment permissions.

### Architecture diagram

The architecture diagram will illustrate the relationship between GitHub Actions, AWS authentication, the Terraform-managed infrastructure and the live application environment.

**Architecture diagram:** To be added.

Suggested location: `docs/architecture/jobclose-architecture.png`

### Application traffic flow

1. A user accesses the application through its public domain.
2. The Application Load Balancer receives the incoming request.
3. The load balancer forwards traffic to the ECS Fargate service.
4. The application communicates with the PostgreSQL database hosted on Amazon RDS.
5. Database credentials are retrieved securely through AWS Secrets Manager.
6. Application logs are sent to Amazon CloudWatch.

### Deployment flow

1. A change is pushed to the GitHub repository.
2. GitHub Actions authenticates with AWS using OIDC.
3. The application workflow builds the Docker image.
4. The image is pushed to Amazon ECR.
5. The workflow registers an updated ECS task definition and deploys it to the ECS service.
6. The workflow waits for the service to stabilise and checks the application health endpoint.

## Deployment Evidence

This section will contain screenshots demonstrating that the infrastructure and application are successfully deployed.

**1. Successful AWS deployment**

Screenshot showing the successful application deployment and running ECS service.

`docs/screenshots/aws-deployment-success.png`

**2. JobClose application running live**

Screenshot showing the application accessible through its production domain.

`docs/screenshots/jobclose-live.png`

Live application: [https://tm.abdulmalikisah.co.uk](https://tm.abdulmalikisah.co.uk)

*Screenshots will be added after capturing the final deployment evidence.*

## Development workflow

JobClose uses Git branches and pull requests to manage changes safely.

Changes are reviewed before being merged into the protected main branch.

## Technology Stack

| Area | Technology |
|---|---|
| Cloud provider | AWS |
| Infrastructure as Code | Terraform |
| Containerisation | Docker |
| Container orchestration | Amazon ECS / Fargate |
| Container registry | Amazon ECR |
| Database | PostgreSQL / Amazon RDS |
| CI/CD | GitHub Actions |
| Authentication | GitHub OIDC and AWS IAM |
| Secrets management | AWS Secrets Manager |
| Monitoring and logging | Amazon CloudWatch |
| Application runtime | Node.js 22 |
| Local database environment | Docker Compose |

## Repository Structure

The repository separates application code, infrastructure configuration and deployment automation.

```text
jobclose/
├── .github/
│   └── workflows/
│       ├── build-push.yml
│       ├── deploy.yml
│       └── destroy.yml
├── app/
│   ├── package.json
│   ├── package-lock.json
│   └── src/
├── terraform/
│   ├── modules/
│   │   ├── networking/
│   │   ├── security/
│   │   ├── iam/
│   │   │   ├── main.tf
│   │   │   ├── github_actions.tf
│   │   │   ├── terraform_permissions_compute.tf
│   │   │   ├── terraform_permissions_data.tf
│   │   │   └── terraform_permissions_networking.tf
│   │   ├── ecr/
│   │   ├── rds/
│   │   ├── ecs/
│   │   └── alb/
│   ├── backend.tf
│   ├── main.tf
│   ├── outputs.tf
│   ├── providers.tf
│   ├── variables.tf
│   └── versions.tf
├── Dockerfile
├── docker-compose.yml
├── .dockerignore
├── .gitignore
├── README.md
└── docs/
    ├── architecture/
    └── screenshots/
```

The Terraform modules separate infrastructure responsibilities. Within the IAM module, permissions are split into dedicated files for GitHub Actions, compute, data and networking to keep policies organised and maintainable.

## Infrastructure as Code with Terraform

Terraform is used to provision and manage the AWS infrastructure.

The initial infrastructure was created manually through the AWS Management Console. I then documented and recreated the infrastructure using Terraform, moving towards a consistent, version-controlled and repeatable approach to infrastructure management.

The Terraform configuration is organised into modules covering networking, security, IAM, ECR, RDS, ECS and the Application Load Balancer.

### Remote state management

Terraform state is stored remotely in an encrypted Amazon S3 bucket.

The backend configuration includes:

- S3 remote state storage.
- Server-side encryption.
- S3 bucket versioning.
- Public access blocking.
- A policy requiring secure transport.
- Native S3 state locking using `use_lockfile`.

This provides a shared state location for infrastructure operations and helps prevent conflicting Terraform changes.

**Reproduction note:** The current backend configuration references a project-specific S3 bucket in `eu-west-2`. Anyone reproducing the infrastructure must create their own state bucket and update `terraform/backend.tf` before initialising Terraform.

## Docker and Container Security

Docker is used to package the application into a consistent container image.

The Dockerfile uses a multi-stage build to compile the application, prepare production dependencies and create a runtime image.

The runtime image uses Node.js 22 and runs as the non-root `node` user.

Container security measures include:

- Non-root container execution.
- Exclusion of `.env` files and Terraform state from the Docker build context.
- Production-only runtime dependencies.
- Container health checks.
- No hardcoded application credentials in the Dockerfile.

### Local container security testing

The application container was tested locally with additional runtime restrictions:

- Read-only root filesystem.
- All Linux capabilities dropped.
- `no-new-privileges` enabled.
- Restricted temporary filesystem.
- Non-root execution.

The container started successfully, connected to PostgreSQL and returned HTTP 200 from the `/health` endpoint.

The same key hardening measures were incorporated into the ECS task definition. The updated Terraform configuration was validated, applied to AWS and verified with the application running successfully.

## CI/CD with GitHub Actions

GitHub Actions automates application deployment and infrastructure management through separate workflows.

### Application deployment

The application workflow:

1. Builds the Docker image.
2. Pushes the image to Amazon ECR using a commit-based image tag.
3. Registers an updated ECS task definition.
4. Updates the ECS service.
5. Waits for the service to become stable.
6. Checks the application's `/health` endpoint.

This provides a repeatable deployment process without manually building and updating containers.

### Infrastructure deployment

The Terraform workflow includes:

- Terraform formatting and validation.
- Backend checks.
- Terraform planning.
- A manual approval requirement before applying infrastructure changes.

The apply process uses a confirmation requirement and a protected GitHub environment.

### Infrastructure destruction

A separate workflow handles infrastructure destruction.

It requires explicit confirmation and uses a protected environment to reduce the risk of accidental resource deletion.

## IAM and Security

Secure authentication between GitHub Actions and AWS is implemented using OpenID Connect (OIDC).

Rather than storing long-lived AWS access keys in GitHub repository secrets, workflows assume AWS IAM roles and obtain temporary credentials through OIDC.

The trust relationship is restricted to the intended GitHub repository and `main` branch.

Application deployment and Terraform infrastructure management use separate IAM roles with distinct permissions.

The application role handles tasks such as pushing images to ECR and updating ECS deployments. The Terraform role is restricted from performing sensitive IAM administration operations.

IAM policy simulation was used to verify that selected IAM write actions were denied to the Terraform role.

This separation supports the principle of least privilege and limits the permissions available to each deployment workflow.

## Monitoring and Health Checks

Amazon CloudWatch collects container logs from ECS.

The application exposes a `/health` endpoint, which is used by the container health check and the application deployment workflow.

A successful health check returns HTTP 200 with the following response:

```json
{
  "status": "ok"
}
```

The deployment workflow also checks the endpoint after deployment to help confirm that the updated application is responding.

## Local Setup and Reproduction

The application and database can be set up locally using Docker and Node.js.

### Prerequisites

- Git
- Docker and Docker Compose
- Node.js 22
- npm

### 1. Clone the repository

```bash
git clone https://github.com/abonegit/jobclose.git
cd jobclose
```

### 2. Configure environment variables

Create a local `.env` file in the project root.

The `.env` file is excluded from Git because it contains environment-specific configuration and may contain credentials.

Configure the required database and application variables locally. At minimum, Docker Compose requires `POSTGRES_PASSWORD` to be set.

Never commit credentials or real environment files to the repository.

### 3. Start PostgreSQL

```bash
docker compose up -d db
```

This starts the PostgreSQL database container only; it does not start the JobClose application.

The database is exposed locally on `127.0.0.1:5433` and uses a persistent Docker volume.

### 4. Build and run the application

```bash
cd app
npm ci
npm run build
npm start
```

The application start script loads environment configuration from the root `.env` file. Ensure the database connection settings match the local PostgreSQL configuration.

### 5. Check the application

Once the application is running:

```bash
curl http://localhost:3000/health
```

A successful response should return HTTP 200 and the application health status.

## Reproducing the AWS Infrastructure

The AWS infrastructure can be recreated using Terraform, provided the required AWS account, permissions and supporting configuration are in place.

Before running Terraform:

1. Set up an AWS account and configure the AWS CLI.
2. Create an S3 bucket for Terraform remote state.
3. Enable bucket versioning and encryption.
4. Block public access and enforce secure transport.
5. Update `terraform/backend.tf` to reference your own bucket and region.
6. Review `terraform/variables.tf` and provide your own domain name and GitHub repository.
7. Configure the required domain and Route 53 resources if using a custom domain.
8. Review the Terraform configuration and required AWS permissions.

Run the following commands:

```bash
cd terraform

terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
```

Review the Terraform plan before applying any infrastructure changes.

### GitHub Actions configuration

To reproduce the CI/CD workflows:

1. Configure the AWS IAM OIDC provider.
2. Create the required deployment roles.
3. Restrict the OIDC trust policy to your own GitHub repository and branch.
4. Review the permissions required by each workflow.
5. Configure the required GitHub environments and protection rules.
6. Update repository-specific configuration in the Terraform and workflow files.
7. Run the Terraform plan workflow and review the proposed changes before approving an apply.

A fresh deployment requires its own AWS configuration and supporting resources. Do not reuse another deployment's credentials, state files or environment configuration.

## Challenges and Solutions

| Challenge | Solution |
|---|---|
| Managing Terraform state across local and CI/CD environments | Configured encrypted S3 remote state, versioning and native state locking. |
| Missing IAM permissions during Terraform planning | Identified denied AWS API calls and added the required least-privilege read permissions. |
| Separating application and infrastructure access | Introduced dedicated IAM roles and tested permission boundaries using IAM policy simulation. |
| Secure GitHub-to-AWS authentication | Implemented OIDC with repository and branch restrictions instead of long-lived AWS access keys. |
| Container runtime security | Tested and applied non-root execution, read-only filesystems and dropped Linux capabilities. |
| Local application and database connectivity | Configured Docker networking and verified successful PostgreSQL connections. |
| Preventing accidental infrastructure changes | Added manual confirmation requirements and protected GitHub environments for apply and destroy workflows. |

## Project Status

The main infrastructure, application deployment pipeline and container security configuration have been implemented and deployed.

| Area | Status |
|---|---|
| Terraform infrastructure | Implemented and deployed |
| S3 remote state and locking | Configured and used |
| Docker multi-stage build | Built and tested |
| Local PostgreSQL and application connectivity | Tested |
| Local container security restrictions | Tested successfully |
| ECS task-definition hardening | Applied and verified in AWS |
| GitHub OIDC authentication | Configured |
| IAM role separation | Implemented and tested |
| GitHub Actions application deployment | Implemented |
| Terraform deployment workflow | Implemented |
| Apply approval and destroy confirmation | Configured |
| ECS and RDS infrastructure | Running in AWS |
| Independent deployment in a separate AWS account | Not yet tested |

## Conclusion

JobClose demonstrates an end-to-end approach to managing a containerised application on AWS, from infrastructure provisioning and image creation through to automated deployment, security and health monitoring.

The project brings together Terraform, Docker, ECS Fargate, GitHub Actions and AWS IAM to provide a structured and repeatable deployment process.