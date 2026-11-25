# Project 1: Deploy a Web App with Docker and CI/CD

A beginner DevOps project. I am learning DevOps by building the full loop in miniature:

**Code → Git → Docker image → CI/CD pipeline → Linux server → Nginx → live URL**

The app itself is tiny (a "Hello World" page). The goal is to learn the pipeline around it.

---

## What I will build

A simple web app that is automatically built and deployed to a cloud Linux server every time I push code to GitHub.

## Tools and skills covered

| Tool | What I will learn |
|------|-------------------|
| Linux | Navigation, file permissions, installing software, SSH |
| Git and GitHub | Commits, branches, pushing code, working with a remote repo |
| Docker | Dockerfile, building images, running containers |
| GitHub Actions | CI/CD pipelines, secrets, automated deployment |
| Nginx | Reverse proxy in front of the app |
| Cloud server | AWS / Oracle / Azure free tier |

## Project plan

### Stage 1: Linux basics and a cloud server
- [ ] Create a free-tier cloud account (AWS, Oracle Cloud, or Azure)
- [ ] Launch a Linux (Ubuntu) virtual machine
- [ ] Connect to it with SSH using a key pair
- [ ] Learn basic commands: `ls`, `cd`, `pwd`, `mkdir`, `cat`, `nano`, `chmod`, `chown`
- [ ] Update the system and install packages with `apt`

### Stage 2: The app and Git/GitHub
- [ ] Write a tiny web app (Python Flask or Node.js) that shows "Hello World"
- [ ] Run it locally and confirm it works
- [ ] Add a `.gitignore`
- [ ] Commit and push the code to this repository
- [ ] Learn the basic Git flow: `add`, `commit`, `push`, `pull`, `branch`

### Stage 3: Docker
- [ ] Install Docker on my machine and on the server
- [ ] Write a `Dockerfile` for the app
- [ ] Build the image with `docker build`
- [ ] Run the container with `docker run` and map ports
- [ ] Push the image to Docker Hub (or GitHub Container Registry)
- [ ] Learn: `docker ps`, `docker logs`, `docker stop`, `docker images`

### Stage 4: CI/CD with GitHub Actions
- [ ] Create a workflow file at `.github/workflows/deploy.yml`
- [ ] On every push to `main`: build the Docker image and push it to the registry
- [ ] Store server details and keys as GitHub Secrets (never in code)
- [ ] Have the pipeline SSH into the server, pull the new image, and restart the container
- [ ] Push a change and watch it go live automatically

### Stage 5: Nginx reverse proxy
- [ ] Install Nginx on the server
- [ ] Configure Nginx to forward traffic from port 80 to the app container
- [ ] Test the app from the browser using the server's public IP

## Final result

A live URL that updates automatically whenever I push new code to GitHub.

## Planned folder structure

```
project1/
├── app/
│   ├── app.py              # the web app
│   └── requirements.txt    # app dependencies
├── Dockerfile
├── .github/
│   └── workflows/
│       └── deploy.yml      # CI/CD pipeline
├── .gitignore
└── README.md
```

## What comes next (future projects)

This project is the base for the rest of my DevOps journey:

- **Terraform:** create the server with code instead of clicking in the console
- **Kubernetes:** run the containers on a cluster
- **Prometheus and Grafana:** monitor the app
- **Ansible:** automate server configuration

## Progress log

| Date | What I did |
|------|------------|
| 2026-11-25 | Created the repo and README, planned the project |

## Notes and lessons learned

_I will add the problems I hit and how I fixed them here. Debugging is where the real learning happens._
