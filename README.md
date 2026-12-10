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

## Step 4 — Install Required Jenkins Plugins

Navigate to:

```text
Manage Jenkins → Plugins → Available plugins
```

Install the following plugins.

| Plugin | Purpose |
| :--- | :--- |
| Pipeline | Pipeline automation |
| Git | Git repository integration |
| GitHub | GitHub integration |
| GitHub Branch Source | Multibranch pipelines |
| Credentials Binding | Secure credential injection |
| SSH Build Agents | Distributed SSH agents |
| SSH Agent | SSH authentication in pipelines |
| JUnit | Test report publishing |
| Pipeline: Stage View | Pipeline visualization |
| Matrix Authorization Strategy | Granular access control |
| Email Extension | Email notifications |
| Workspace Cleanup | Workspace management |
| Timestamper | Build log timestamps |

Restart Jenkins if required.

## Step 5 — Configure Jenkins Security

Navigate to:

```text
Manage Jenkins → Security
```

Configure the following:

- Disable public user registration.
- Disable anonymous access.
- Enable Matrix-based security.
- Restrict administrative permissions.
- Retain CSRF protection.
- Configure authenticated user permissions.
- Use HTTPS when exposing Jenkins through a reverse proxy.

Create separate Jenkins accounts for:

| User | Responsibility |
| :--- | :--- |
| jenkins-admin | Jenkins administration |
| developer | Build execution and pipeline access |
| release-manager | Production deployment approval |

Grant the release manager the necessary job access and approval permissions.

Ensure the administrator retains full administrative access before saving authorization changes.

## Step 6 — Prepare the Jenkins Build Agent

Execute on the Jenkins agent server.

```bash
sudo apt update

sudo apt install -y \
    openjdk-21-jdk \
    maven \
    git \
    docker.io \
    openssh-server
```

Start Docker.

```bash
sudo systemctl enable --now docker
```

Create a dedicated Jenkins agent user.

```bash
sudo adduser --disabled-password --gecos "" jenkins-agent
```

Add the agent user to the Docker group.

```bash
sudo usermod -aG docker jenkins-agent
```

Create the agent working directory.

```bash
sudo mkdir -p /opt/jenkins-agent

sudo chown -R jenkins-agent:jenkins-agent \
    /opt/jenkins-agent
```

Verify installed tools.

```bash
java -version
mvn -version
git --version
docker --version
```

## Step 7 — Configure SSH Authentication for the Build Agent

Execute on the Jenkins controller.

```bash
sudo -u jenkins mkdir -p /var/lib/jenkins/.ssh

sudo -u jenkins ssh-keygen \
    -t ed25519 \
    -f /var/lib/jenkins/.ssh/agent_key \
    -N ""
```

Display the public key.

```bash
sudo cat /var/lib/jenkins/.ssh/agent_key.pub
```

On the build agent, create the SSH directory.

```bash
sudo install -d \
    -m 700 \
    -o jenkins-agent \
    -g jenkins-agent \
    /home/jenkins-agent/.ssh
```

Add the public key to:

```text
/home/jenkins-agent/.ssh/authorized_keys
```

Configure permissions.

```bash
sudo chown jenkins-agent:jenkins-agent \
    /home/jenkins-agent/.ssh/authorized_keys

sudo chmod 600 \
    /home/jenkins-agent/.ssh/authorized_keys
```

Verify the agent server's SSH host key fingerprint using a trusted administration channel.

Test the connection from the controller.

```bash
sudo -u jenkins ssh \
    -i /var/lib/jenkins/.ssh/agent_key \
    jenkins-agent@AGENT_IP
```
### connection
![connecting](screenshots/jkconnect.png)
   

## Step 8 — Add SSH Credentials to Jenkins

Navigate to:

```text
Manage Jenkins
    → Credentials
    → System
    → Global credentials
    → Add Credentials
```

Configure:

| Field | Value |
| :--- | :--- |
| Kind | SSH Username with private key |
| ID | jenkins-agent-ssh |
| Username | jenkins-agent |
| Private Key | Contents of agent_key |

Never commit the private key to GitHub.
## Step 9 — Register the Jenkins Build Agent

Navigate to:

```text
Manage Jenkins → Nodes → New Node
```

Configure:

| Field | Value |
| :--- | :--- |
| Node Name | linux-build-agent |
| Type | Permanent Agent |
| Number of Executors | 1 |
| Remote Root Directory | /opt/jenkins-agent |
| Labels | linux docker maven |
| Launch Method | Launch agents via SSH |
| Host | AGENT_IP |
| Credentials | jenkins-agent-ssh |
| Host Key Verification | Verified known host or manually provided key |

Save and launch the agent.

Verify that the agent status is online.

After confirming the agent works, configure the Jenkins built-in node with zero executors.

```text
Manage Jenkins → Nodes → Built-In Node → Configure
```

This prevents application builds from running directly on the Jenkins controller.
### node
![connecting](screenshots/jknode.png)


## Step 10 — Build and Test the Application Manually


Run the unit tests locally if Java and Maven are installed.

```bash
mvn clean test
```

Expected result:

```text
Tests run: 1
Failures: 0
Errors: 0
BUILD SUCCESS
```
```bash
mvn clean package
```

Verify the generated artifact.

```bash
ls -lh target/
```

Expected artifact:

```text
target/enterprise-app.jar
```

Run the application.

```bash
java -jar target/enterprise-app.jar
```

Open another terminal and test the application.

```bash
curl http://localhost:8080
```

```bash
curl http://localhost:8080/actuator/health
```

Expected health response:

```json
{"status":"UP"}
```

Verify Docker.

```bash
sudo -u deploy docker ps
```

Build the Docker image.

```bash
docker build -t enterprise-app:local .
```

Run the container.

```bash
docker run -d \
    --name enterprise-app-test \
    -p 8090:8080 \
    enterprise-app:local
```

Validate the container.

```bash
docker ps
docker logs enterprise-app-test
curl http://localhost:8090/actuator/health
```

Remove the test container.

```bash
docker rm -f enterprise-app-test
```

Stop the manually started application after testing.


## Step 11 — Configure Docker Hub Registry

Create a Docker Hub repository named:

```text
enterprise-app
```

Create a Docker Hub access token with the permissions required to publish images.

Navigate to Jenkins Credentials and create:

| Field | Value |
| :--- | :--- |
| Kind | Username with password |
| ID | dockerhub-credentials |
| Username | Docker Hub username |
| Password | Docker Hub access token |

Do not use plaintext registry passwords inside Jenkinsfiles.

For this lab, a public image repository simplifies deployment.

For private repositories, configure separate read-only registry credentials on the deployment servers.

### Docker Hub
![connecting](screenshots/dockerrep.png)
![connecting](screenshots/dktoken.png)


## Step 12 — Prepare Staging and Production Servers

Execute on both deployment servers.

```bash
sudo apt update

sudo apt install -y \
    docker.io \
    curl \
    openssh-server
```

Enable Docker and SSH.

```bash
sudo systemctl enable --now docker
sudo systemctl enable --now ssh
```

Create a dedicated deployment user.

```bash
sudo adduser --disabled-password --gecos "" deploy
```

Grant Docker access.

```bash
sudo usermod -aG docker deploy
```

Create the deployment directory.

```bash
sudo mkdir -p /opt/enterprise-app

sudo chown deploy:deploy /opt/enterprise-app
```

The deployment user has root-equivalent Docker privileges and must be treated as a privileged service account.

## Step 13 — Configure Deployment SSH Credentials

Generate a dedicated deployment SSH key on a trusted administration machine.

```bash
ssh-keygen -t ed25519 -f jenkins_deploy_key
```

Use a passphrase if supported by your credential workflow.

Add the public key to the deployment user's `authorized_keys` file on both deployment servers.

Configure the required ownership and permissions.

```bash
sudo chown -R deploy:deploy /home/deploy/.ssh

sudo chmod 700 /home/deploy/.ssh

sudo chmod 600 /home/deploy/.ssh/authorized_keys
```
### Credentials
![Credentials](screenshots/credn.png)

Add the private key to Jenkins Credentials.

| Field | Value |
| :--- | :--- |
| Kind | SSH Username with private key |
| ID | deployment-ssh-key |
| Username | deploy |
| Private Key | Deployment private key |

Configure verified SSH host keys in the Jenkins agent user's `known_hosts` file.

Do not disable SSH host key verification.

For stronger environment isolation, use separate staging and production deployment keys.


## Step 14 — Create the Jenkins Pipeline Job

Navigate to:

```text
Jenkins Dashboard → New Item
```

Configure:

| Field | Value |
| :--- | :--- |
| Item Name | enterprise-cicd-pipeline |
| Job Type | Pipeline |
| Definition | Pipeline script from SCM |
| SCM | Git |
| Repository URL | GitHub application repository |
| Branch Specifier | */main |
| Script Path | Jenkinsfile |

For private repositories, configure appropriate GitHub repository credentials.

Save the pipeline.

Select:

```text
Build Now
```

## Step 15 — Validate the Pipeline Execution

Verify the following pipeline stages.

| Stage | Expected Result |
| :--- | :--- |
| Checkout | Source code retrieved |
| Compile | Java compilation successful |
| Unit Testing | All tests passed |
| Package Application | JAR artifact generated |
| Build Docker Image | Container image created |
| Publish Docker Image | Image pushed to Docker Hub |
| Deploy to Staging | Staging container running |
| Staging Validation | Health and version checks passed |
| Production Approval | Authorized approval received |
| Deploy to Production | Production container running |
| Production Validation | Health and version checks passed |

Navigate to the Jenkins build page and inspect:

- Console Output.
- Stage View.
- Test Results.
- Build Artifacts.
- Build Duration.
- Build History.
### build
![approve](screenshots/approve.png)
![staging](screenshots/jkstag.png)
![build](screenshots/bild.png)
![productionn](screenshots/prodt.png)


## Step 16 — Configure GitHub Webhooks

Open the GitHub application repository.

Navigate to:

```text
Settings → Webhooks → Add webhook
```

Configure:

| Field | Value |
| :--- | :--- |
| Payload URL | https://JENKINS_DOMAIN/github-webhook/ |
| Content Type | application/json |
| Secret | Strong webhook secret |
| Events | Push events |
| Active | Enabled |

Configure the matching webhook secret in the Jenkins GitHub integration.

Open the Jenkins pipeline configuration.

Enable:

```text
GitHub hook trigger for GITScm polling
```

Save the configuration.

Make a test commit.

```bash
git commit --allow-empty -m "test: verify GitHub webhook"

git push origin main
```

Verify that Jenkins automatically starts a new build.


## Step 17 — Configure SCM Polling as an Alternative

If the Jenkins controller cannot receive GitHub webhooks, configure:

```text
Build Triggers → Poll SCM
```

Use:

```text
H/5 * * * *
```

Jenkins checks the repository approximately every five minutes and starts a build when changes are detected.

Use either the webhook or polling strategy as appropriate for the environment.

## Step 18 — Validate Staging and Production Deployments

Access the staging application.

```bash
curl http://STAGING_SERVER_IP:8081
```

```bash
curl http://STAGING_SERVER_IP:8081/version
```

```bash
curl http://STAGING_SERVER_IP:8081/actuator/health
```

Access the production application.

```bash
curl http://PRODUCTION_SERVER_IP:8082
```

```bash
curl http://PRODUCTION_SERVER_IP:8082/version
```

```bash
curl http://PRODUCTION_SERVER_IP:8082/actuator/health
```

Verify the running containers on each deployment server.

```bash
docker ps
docker images
docker logs enterprise-production
```

Verify that staging and production use the same versioned application image after approval.
