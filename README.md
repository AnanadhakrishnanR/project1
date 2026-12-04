# Automated Deployment of a Node.js Application on AWS EC2 using Docker and GitHub Actions

[![Build, push and deploy](https://github.com/AnanadhakrishnanR/project1/actions/workflows/deploy.yml/badge.svg)](https://github.com/AnanadhakrishnanR/project1/actions/workflows/deploy.yml)

## Overview

A hands-on DevOps project that implements a complete CI/CD workflow for a small Node.js (Express) application. The application is intentionally minimal; the focus is the delivery pipeline around it.

On every push to `main`, GitHub Actions builds a Docker image, publishes it to Docker Hub, connects to an AWS EC2 instance over SSH, and replaces the running container with the new version. No manual steps are performed on the server after setup.

**Repository:** https://github.com/AnanadhakrishnanR/project1
**Container image:** `iamanandhakrishnanr/project1` (Docker Hub)

### Delivery flow

```
Code → Git/GitHub → GitHub Actions → Docker image → Docker Hub → AWS EC2 → running container
```

## Architecture

```
Developer workstation
        |
        |  git push (main)
        v
GitHub repository
        |
        |  triggers GitHub Actions (.github/workflows/deploy.yml)
        v
┌──────────────────────────────┐        ┌──────────────────────────────────────┐
│ Job 1: build-and-push        │        │ Job 2: deploy (needs: build-and-push)│
│  - check out code            │        │  - SSH into the EC2 instance         │
│  - build Docker image        │ -----> │  - docker pull (new image)           │
│  - push to Docker Hub        │        │  - remove the old container          │
│    (tags: latest, commit ID) │        │  - run the new container (port 3000) │
└──────────────────────────────┘        └──────────────────────────────────────┘
                                                          |
                                          AWS EC2 (Ubuntu, ap-south-1)
                                                          |
                                           http://<public-ip>:3000
```

## Tech Stack

| Area | Technology |
|------|------------|
| Cloud | AWS EC2 (`t3.micro`, Ubuntu, free tier, region ap-south-1), Security Groups |
| Application | Node.js, Express |
| Containerization | Docker (`node:24-alpine` base image), Docker Hub |
| CI/CD | GitHub Actions |
| Version control | Git, GitHub |
| Server access | OpenSSH, MobaXterm |
| Operating system | Linux (Ubuntu) |

## CI/CD Pipeline

The workflow is defined in `.github/workflows/deploy.yml` and runs on every push to the `main` branch.

| Job | Steps |
|-----|-------|
| `build-and-push` | Check out the code (`actions/checkout`), set up Docker Buildx, log in to Docker Hub (`docker/login-action`), build and push the image (`docker/build-push-action`) |
| `deploy` | Runs only after `build-and-push` succeeds. Connects to EC2 using `appleboy/ssh-action`, pulls the new image, removes the old container, starts a new one with `--restart unless-stopped`, and prunes unused images |

**Image tagging:** each build is pushed with two tags, `latest` and the Git commit SHA, so every deployed version can be traced to an exact commit.

**Secrets used by the pipeline** (stored in GitHub, never in the repository): `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`, `EC2_HOST`, `EC2_USER`, `EC2_SSH_KEY`.

## Repository Structure

```
project1/
├── .github/
│   └── workflows/
│       └── deploy.yml    # CI/CD pipeline (build, push, deploy)
├── app/
│   ├── app.js            # Express application
│   └── package.json      # dependencies and start script
├── Dockerfile            # image build instructions
├── .dockerignore         # files excluded from the image
├── .gitignore            # files excluded from Git (node_modules, .venv, *.pem, .env)
└── README.md
```

**Application endpoints**

| Route | Response |
|-------|----------|
| `/` | Hello World page |
| `/health` | `{"status":"ok"}` (health check) |

## Implementation Summary

### Stage 1: Linux and cloud infrastructure
- Provisioned an Ubuntu EC2 instance (`t3.micro`, ap-south-1) and created an SSH key pair.
- Configured the security group to allow SSH (22) and HTTP (80).
- Connected over SSH using MobaXterm.
- Practiced Linux file management, permissions and package management with `apt`.
- Installed Git, Node.js and npm on the server.

### Stage 2: Application and source control
- Built a Node.js + Express application with a root route and a `/health` route.
- Defined dependencies and the start script in `package.json`.
- Configured `.gitignore` so dependencies, virtual environments, private keys and `.env` files are never committed.
- Published the code to GitHub and ran it on the EC2 instance.
- Opened port 3000 in the security group to access the application.

### Stage 3: Containerization
- Installed Docker on the server, enabled it as a system service, and added the user to the `docker` group.
- Wrote a `Dockerfile` that installs production dependencies only and runs the application as the non-root `node` user.
- Added a `.dockerignore` to keep unnecessary and sensitive files out of the image.
- Built and ran the container with port mapping, and managed its lifecycle (`ps`, `logs`, `stop`, `start`, `rm`).
- Pushed the image to Docker Hub using an access token, then pulled and ran it with a restart policy (`--restart unless-stopped`).

### Stage 4: CI/CD automation
- Created a GitHub Actions workflow with a build-and-push job and a dependent deploy job.
- Stored the Docker Hub token and server connection details as GitHub Secrets.
- Generated a dedicated SSH key pair for deployments: the public key is on the server, the private key is held only in GitHub Secrets.
- Verified the full loop: a code change pushed to `main` is built, published and deployed automatically, and the live page updates without any manual action on the server.

## Security Practices

- Credentials are stored in GitHub Secrets and referenced from the workflow; none are committed to the repository.
- A dedicated SSH key is used for deployments, separate from the AWS `.pem` key, so it can be revoked independently.
- Docker Hub and Git authentication use access tokens, not account passwords.
- The container runs as a non-root user.
- `.gitignore` and `.dockerignore` exclude private keys (`*.pem`), `.env` files and local environments.
- Compromised or exposed keys are replaced rather than reused.

---

## Commands

### Stage 1: Linux and cloud infrastructure

```bash
# Connect to the server (MobaXterm does the same through its GUI)
ssh -i key.pem ubuntu@<public-ip>
chmod 400 key.pem          # key readable only by me; SSH rejects keys that are too open
exit                       # close the SSH session

# Navigation and files
pwd                        # which folder am I in
ls                         # list files
ls -l                      # list with permissions, owner, size
cd folder                  # move into a folder (cd .. = up one, cd ~ = home)
mkdir name                 # create a folder
touch file                 # create an empty file
cp a b                     # copy
mv a b                     # move or rename
rm file                    # delete (no recycle bin)
cat file                   # print a file
nano file                  # text editor (Ctrl+O save, Ctrl+X exit)

# Permissions
chmod 400 file             # change who can read/write/run a file
chown ubuntu file          # change the owner of a file
sudo <command>             # run a command as administrator

# Install software
sudo apt update            # refresh the package list (installs nothing)
sudo apt upgrade -y        # upgrade installed packages
sudo apt install nodejs npm git -y
node --version
git --version
```

### Stage 2: Application and source control

```bash
# On the local machine: first push to GitHub
git init
git add .
git commit -m "Add Node.js app"
git branch -M main
git remote add origin https://github.com/AnanadhakrishnanR/project1.git
git push -u origin main

# Normal workflow after that
git status                 # what changed
git add .
git commit -m "message"
git push

# Branches
git checkout -b new-branch # create and switch to a branch
git merge new-branch       # merge it into the current branch

# Run the app locally
cd app
npm install                # download dependencies into node_modules/
npm start                  # runs: node app.js
curl http://localhost:3000 # test from the same machine

# On the server: get the code and run it
git clone https://github.com/AnanadhakrishnanR/project1.git
cd project1/app
npm install
npm start                  # Ctrl+C stops it
git pull                   # download the latest code later
```

### Stage 3: Containerization

```bash
# Install Docker on the server
sudo apt install docker.io -y
sudo systemctl enable --now docker   # start now and on every boot
sudo usermod -aG docker ubuntu       # use docker without sudo (log out and back in after)
docker --version

# Build and run
docker build -t project1 .           # build an image; the "." (current folder) is required
docker run -d -p 3000:3000 --name project1 project1
#   -d = background, -p server-port:container-port, --name = container name, last word = image

# Inspect and manage
docker ps                  # running containers
docker ps -a               # all containers, including stopped ones
docker logs project1       # container output
docker stop project1       # stop (container still exists)
docker start project1      # start the same container again
docker rm -f project1      # remove the container and free its name
docker images              # list images
docker rmi <image>         # remove an image (remove its containers first)

# Docker Hub
docker login -u iamanandhakrishnanr  # password = access token
docker tag project1 iamanandhakrishnanr/project1:latest
docker push iamanandhakrishnanr/project1:latest
docker pull iamanandhakrishnanr/project1:latest
docker logout              # remove the saved login when finished

# Run from the Docker Hub image with automatic restart
docker rm -f project1
docker run -d -p 3000:3000 --restart unless-stopped --name project1 iamanandhakrishnanr/project1:latest
curl http://localhost:3000
```

### Stage 4: CI/CD with GitHub Actions

```bash
# Push the workflow file (local machine, from the project root folder)
git add .
git commit -m "Add GitHub Actions workflow"
git push

# Create the SSH key pair for GitHub (on the server)
ssh-keygen -t ed25519 -f ~/github-deploy-key -N "" -C "github-actions"
cat ~/github-deploy-key.pub >> ~/.ssh/authorized_keys   # public key: server accepts it
cat ~/github-deploy-key    # private key: copy ALL of it, including the BEGIN and END lines
rm ~/github-deploy-key     # after saving it in GitHub Secrets, delete it from the server

# What the deploy job runs on the server
docker pull iamanandhakrishnanr/project1:latest
docker rm -f project1 || true        # "|| true" avoids failing if no container exists
docker run -d -p 3000:3000 --restart unless-stopped --name project1 iamanandhakrishnanr/project1:latest
docker image prune -f                # delete old unused images to save disk space

# Check the result on the server
docker ps
curl http://localhost:3000
```

**Where each key or token goes (they are all different):**

| Key or token | Where it goes |
|---|---|
| `.pem` key from AWS | Only on my local machine, used by MobaXterm. Never in the repo. |
| Git push token (GitHub Personal Access Token) | Typed as the password when `git push` asks (needed when pushing from the server) |
| Docker Hub access token | Typed as the password at `docker login`, and saved as GitHub Secret `DOCKERHUB_TOKEN` |
| SSH **public** key (`.pub`) | Appended to `~/.ssh/authorized_keys` on the server |
| SSH **private** key | Saved in GitHub Secret `EC2_SSH_KEY` (complete, with BEGIN and END lines), then deleted from the server |
| Server address and user | GitHub Secrets `EC2_HOST` (public IP) and `EC2_USER` (`ubuntu`) |

GitHub Secrets are added at: repo → Settings → Secrets and variables → Actions → New repository secret. The workflow file only contains placeholders like `${{ secrets.DOCKERHUB_TOKEN }}`, so it is safe to push.

---

## Remember

1. **Remember: the public IP changes every time the EC2 instance is stopped and started.** After a restart, use the new IP in the browser and update the `EC2_HOST` secret in GitHub. If the instance is stopped, or `EC2_HOST` is old, the deploy job fails with a timeout while the build job still passes.

2. **Remember: if the app runs but the browser cannot reach it, check the security group first.** The firewall only allowed ports 22 and 80, so port 3000 was blocked until an inbound rule (Custom TCP, port 3000) was added.

3. **Remember: a container runs from an image, not from the files on disk.** `git pull`, `docker stop` and `docker start` never change a running app. To deploy a new version, a new image and a new container are needed: pull the new image, `docker rm -f` the old container, then `docker run` again. Container names must be unique, which is why the old one must be removed first. This is exactly what the deploy job automates.

4. **Remember: GitHub no longer accepts a password for `git push`.** Use a Personal Access Token as the password (fine-grained, Contents read/write on this repo). Better still, edit and push from the local machine and keep the server only for running the app.

5. **Remember: the private SSH key in the GitHub Secret must include the full `-----BEGIN OPENSSH PRIVATE KEY-----` and `-----END OPENSSH PRIVATE KEY-----` lines.** Without them the deploy job failed with `ssh: no key found`. Re-run only the failed job after fixing the secret.

6. **Remember: never put tokens or private keys in any file, chat or screenshot.** Secrets live only in GitHub Secrets; the workflow file only references them. If a key is ever exposed, treat it as leaked: delete it, generate a new one, and update the secret. Run `docker logout` on the server when finished, because Docker saves the login unencrypted.

---

## Key Concepts

- **SSH key pair:** the private key proves identity; the public key is the lock on the server. The `.pem` file is a private key and must never be shared.
- **Security group:** AWS's virtual firewall for an instance. Inbound rules decide which ports are open.
- **Ports:** 22 = SSH, 80 = HTTP, 3000 = the application.
- **`0.0.0.0` binding:** `app.listen(PORT, "0.0.0.0")` makes the app accept outside connections, not only local ones.
- **`package.json`:** lists dependencies and scripts. `node_modules` is not in Git because `npm install` rebuilds it.
- **Stop vs terminate:** stopping keeps the disk but changes the public IP and kills running processes. Terminating deletes the instance.
- **Dockerfile, image, container:** the Dockerfile is the recipe, the image is the packaged result, and a container is a running instance of an image.
- **Port mapping (`-p server:container`):** the left number is the port the outside world uses on the server, the right is the port the app uses inside the container. The security group must allow the left number.
- **CMD vs ENTRYPOINT:** both set what runs when a container starts. ENTRYPOINT is the fixed program, CMD is the default command and is easy to override. This project uses `CMD ["node", "app.js"]`.
- **Volumes vs bind mounts:** container files are deleted when the container is removed. A volume is storage managed by Docker (best for persistent data); a bind mount maps a host folder (best for development). This app stores no data, so it needs neither.
- **Docker Hub:** an online registry for images, so any server can `docker pull` them.
- **CI/CD:** CI automatically builds the code on every push; CD automatically deploys it.
- **Workflow, runner, secrets:** a workflow is a YAML file in `.github/workflows/`; a runner is the temporary GitHub machine that runs it; secrets are encrypted values GitHub fills in at run time.
- **Image tags:** `latest` is the newest version; the commit-ID tag lets me trace or roll back to any exact version.
- **`needs:` between jobs:** the deploy job only starts after the build job succeeds.

## Scope

- Single EC2 instance with one container; the application is served over HTTP on port 3000.
- The deployment replaces the running container with the new one (stop and start), so there is a short interruption during each deploy.
- The EC2 public IP changes after a stop/start, so the `EC2_HOST` secret is updated manually when the instance is restarted.
- The application is a minimal Hello World service, built to practice the delivery pipeline rather than application features.

## Timeline

| Date | Milestone |
|------|-----------|
| 2026-11-25 | Created the repository and README, planned the project |
| 2026-11-26 | Launched EC2, connected over SSH, built the Node.js app, pushed to GitHub, deployed it on EC2 |
| 2026-11-28 | Installed Docker, wrote the Dockerfile, ran the app as a container, pushed the image to Docker Hub |
| 2026-12-03 | Built the GitHub Actions pipeline, added secrets and a deploy key, and verified that a code push updates the live site automatically |
