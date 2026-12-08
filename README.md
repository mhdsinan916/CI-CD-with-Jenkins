# Enterprise CI/CD with Jenkins

![Jenkins](https://img.shields.io/badge/Jenkins-CI%2FCD-D24939?style=flat-square&logo=jenkins&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Containers-2496ED?style=flat-square&logo=docker&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-Ubuntu-E95420?style=flat-square&logo=ubuntu&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-Version_Control-181717?style=flat-square&logo=github)
![Maven](https://img.shields.io/badge/Maven-Build_Automation-C71A36?style=flat-square&logo=apachemaven)
![Level](https://img.shields.io/badge/Level-Advanced-0F172A?style=flat-square)

---

## 1. Project Overview

This project demonstrates the implementation of an enterprise-style Continuous Integration and Continuous Delivery pipeline using Jenkins.

The pipeline automates application source code checkout, compilation, unit testing, artifact generation, container image creation, registry integration, staging deployment, production approval, application deployment, and rollback.

The infrastructure follows a distributed Jenkins architecture where the Jenkins controller manages pipelines and dedicated build agents execute application builds.

## 2. Project Objectives

- Configure a Jenkins controller and distributed build agents.
- Implement secure Jenkins authentication and authorization.
- Integrate GitHub repositories with Jenkins.
- Configure automated pipeline triggers using webhooks.
- Implement declarative pipelines using Jenkinsfile.
- Automate Java application compilation using Maven.
- Execute automated unit tests.
- Publish test reports and archive build artifacts.
- Build and publish versioned Docker images.
- Manage credentials securely using Jenkins Credentials.
- Configure staging and production environments.
- Implement manual production deployment approval.
- Implement application health checks.
- Configure automated deployment rollback.
- Implement multibranch pipelines.
- Implement Jenkins Shared Libraries.
- Configure pipeline notifications.
- Implement Jenkins backup and recovery.
- Troubleshoot pipeline and deployment failures.

## 3. Architecture

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B -->|Webhook| C[Jenkins Controller]
    C --> D[Jenkins Build Agent]

    D --> E[Source Code Checkout]
    E --> F[Maven Build]
    F --> G[Unit Testing]
    G --> H[Artifact Archiving]
    H --> I[Docker Image Build]
    I --> J[Container Registry]

    J --> K[Staging Deployment]
    K --> L[Health Check]
    L --> M{Manual Approval}

    M -->|Approved| N[Production Deployment]
    M -->|Rejected| O[Pipeline Aborted]

    N --> P{Health Check}
    P -->|Success| Q[Deployment Completed]
    P -->|Failure| R[Rollback]

    Q --> S[Notifications]
    R --> S

```
### Architecture
![Architecture](screenshots/jenkisarch.png)
   

## 4. Technology Stack

| Technology | Purpose |
| :--- | :--- |
| Jenkins | CI/CD orchestration |
| Git | Version control |
| GitHub | Source code repository |
| Java 21 | Application runtime |
| Spring Boot | Sample web application |
| Maven | Build and dependency management |
| JUnit | Automated unit testing |
| Docker | Application containerization |
| Docker Hub | Container image registry |
| SSH | Remote deployment |
| Linux | Infrastructure operating system |
| Bash | Deployment automation |
| Jenkins Shared Libraries | Reusable pipeline logic |
| GitHub Webhooks | Automated pipeline triggers |

## 5. Lab Environment

| Server | Purpose | Recommended Configuration |
| :--- | :--- | :--- |
| jenkins-controller | Pipeline orchestration | 2 vCPU, 4 GB RAM, 30 GB Disk |
| jenkins-agent | Build and test execution | 2 vCPU, 4 GB RAM, 30 GB Disk |
| staging-server | Application testing | 2 vCPU, 2 GB RAM, 20 GB Disk |
| production-server | Production deployment | 2 vCPU, 2 GB RAM, 20 GB Disk |

Operating System: Ubuntu Server 24.04 LTS

The infrastructure can be deployed using local virtual machines or cloud-based virtual machines.

For a resource-constrained lab, staging and production can run on the same deployment server using different ports. Separate servers are recommended for environment isolation.

## 6. Network Requirements

| Port | Protocol | Purpose |
| :--- | :--- | :--- |
| 22 | TCP | SSH and agent communication |
| 8080 | TCP | Jenkins web interface |
| 8081 | TCP | Staging application |
| 8082 | TCP | Production application |
| 443 | TCP | GitHub, registry and HTTPS communication |

Restrict SSH access to authorized administration and deployment hosts.

Do not expose the Jenkins controller or application management interfaces directly to the public internet without appropriate security controls.

---

## 7. Implementation

## Step 1 — Prepare the Linux Servers

Execute the following commands on all servers.

```bash
sudo apt update
sudo apt upgrade -y

sudo apt install -y \
    curl \
    wget \
    git \
    unzip \
    ca-certificates \
    openssh-server
```

Enable SSH.

```bash
sudo systemctl enable --now ssh
```

Configure the hostname on each respective server.

```bash
sudo hostnamectl set-hostname jenkins-controller
```

```bash
sudo hostnamectl set-hostname jenkins-agent
```

```bash
sudo hostnamectl set-hostname staging-server
```

```bash
sudo hostnamectl set-hostname production-server
```

Verify the server configuration.

```bash
hostnamectl
ip addr
free -h
df -h
```

## Step 2 — Install Java on the Jenkins Controller

```bash
sudo apt install -y openjdk-21-jdk
```

Verify Java.

```bash
java -version
javac -version
```

## Step 3 — Install Jenkins

Add the Jenkins LTS repository signing key.

```bash
sudo mkdir -p /etc/apt/keyrings

sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
```

Add the Jenkins repository.

```bash
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | \
sudo tee /etc/apt/sources.list.d/jenkins.list
```

Install Jenkins.

```bash
sudo apt update
sudo apt install -y jenkins
```

Start and enable Jenkins.

```bash
sudo systemctl enable --now jenkins
```

Verify Jenkins.

```bash
sudo systemctl status jenkins
sudo ss -lntp | grep 8080
```

Retrieve the initial administrator password.

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Access Jenkins using:

```text
http://JENKINS_CONTROLLER_IP:8080
```

Complete the initial setup:

1. Enter the initial administrator password.
2. Install suggested plugins.
3. Create an administrator account.
4. Configure the Jenkins instance URL.
5. Complete the installation.

   ### Dashboard
![Dashboard](screenshots/jenkis1.png)
![Dashboard](screenshots/jenkis2.png)


