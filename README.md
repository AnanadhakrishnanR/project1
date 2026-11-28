# Project 1: Deploy a Node.js Web App on AWS EC2 with Docker and CI/CD

A beginner DevOps project. I am learning DevOps by building the full loop in miniature:

**Code → Git/GitHub → Linux server (AWS EC2) → Docker → Docker Hub → CI/CD → Nginx → live URL**

The app itself is tiny (a "Hello World" page). The goal is to learn the pipeline around it.

**Repo:** https://github.com/AnanadhakrishnanR/project1
**Docker Hub image:** `iamanandhakrishnanr/project1`

---

## Status

| Stage | Topic | Status |
|-------|-------|--------|
| 1 | Linux basics and a cloud server (AWS EC2) | Done |
| 2 | App + Git/GitHub, running it on the server | Done |
| 3 | Docker (build, run, push to Docker Hub) | In progress (restart policy and pull-from-Hub test pending) |
| 4 | CI/CD with GitHub Actions | Not started |
| 5 | Nginx reverse proxy | Not started |

## Architecture (current state)

```
My laptop (PyCharm, Git, MobaXterm)
        |
        |  git push
        v
GitHub repository  --->  git clone / git pull  --->  AWS EC2 (Ubuntu, ap-south-1 Mumbai)
                                                          |
                                                   docker build  --->  image: project1
                                                          |                  |
                                                   docker run                | docker push
                                                          |                  v
                                          Container (app on port 3000)    Docker Hub
                                                          |
                                         Browser: http://<public-ip>:3000
```

## Tools used

| Tool | Purpose |
|------|---------|
| AWS EC2 (t3.micro, Ubuntu 26.04 LTS, free tier) | The Linux server |
| MobaXterm | SSH client to connect to the server from Windows |
| PyCharm | Code editor on my laptop |
| Git and GitHub | Version control and code hosting |
| Node.js, npm, Express | The web app and its dependency manager |
| Docker | Packages the app into an image and runs it as a container |
| Docker Hub | Online storage for Docker images |
| AWS Security Groups | Virtual firewall for the server |

---

## What I did

### Stage 1: Linux basics and a cloud server
1. Created an EC2 instance (Ubuntu, `t3.micro`, region ap-south-1) and downloaded a `.pem` key pair.
2. Allowed ports **22** (SSH) and **80** (HTTP) in the security group.
3. Connected from Windows using **MobaXterm** (SSH session: host = public IP, user = `ubuntu`, private key = the `.pem` file, port 22).
4. Practiced basic Linux navigation, file commands and permissions.
5. Updated the server and installed Git, Node.js and npm.

### Stage 2: The app and Git/GitHub
1. Wrote a small **Node.js + Express** app in `app/app.js` with two routes:
   - `/` returns the Hello World page
   - `/health` returns `{"status":"ok"}` (a health check, useful later for Docker and monitoring)
2. Defined the app's dependencies and start command in `app/package.json` (Node's equivalent of Python's `requirements.txt`).
3. Added a `.gitignore` so that `node_modules/`, `.venv/`, `*.pem` and `.env` are never pushed to GitHub.
4. Ran the app locally, then committed and pushed it to GitHub.
5. On the server: cloned the repo, ran `npm install` and `npm start`.
6. Opened port **3000** in the security group and confirmed the app loads in a browser at `http://<public-ip>:3000`.

### Stage 3: Docker
1. Installed Docker on the EC2 server, enabled it to start on boot, and added my user to the `docker` group.
2. Wrote a `Dockerfile` (Node 24 Alpine base image, installs production dependencies, runs the app with `CMD ["node", "app.js"]`) and a `.dockerignore` so `.git`, `.venv`, `.env` and `*.pem` never enter the image.
3. Built the image with `docker build -t project1 .`.
4. Ran it as a container with `docker run -d -p 3000:3000 --name project1 project1` and confirmed the app loads in the browser.
5. Practiced the container lifecycle: `docker ps`, `docker ps -a`, `docker logs`, `docker stop`, `docker start`, `docker rm -f`.
6. Created a Docker Hub account and an access token, logged in from the server, tagged the image as `iamanandhakrishnanr/project1:latest` and pushed it to Docker Hub.

### Project structure

```
project1/
├── app/
│   ├── app.js            # the Express web app
│   └── package.json      # dependencies + start script
├── Dockerfile            # recipe to build the image
├── .dockerignore         # files kept out of the image
├── .gitignore
└── README.md
```

---

## Commands I learned

### Connecting to the server
| Command | What it does |
|---------|--------------|
| `ssh -i key.pem ubuntu@<public-ip>` | Connects to the server over SSH (MobaXterm does the same thing through its GUI) |
| `chmod 400 key.pem` | Makes the key readable only by me. SSH refuses keys that are too open |
| `exit` | Closes the SSH session |

### Linux navigation and files
| Command | What it does |
|---------|--------------|
| `pwd` | Shows which folder I am in |
| `ls` | Lists files in the current folder |
| `ls -l` | Lists files with permissions, owner and size |
| `cd folder` | Moves into a folder (`cd ..` goes up one level, `cd ~` goes home) |
| `mkdir name` | Creates a folder |
| `touch file` | Creates an empty file |
| `cp a b` | Copies a file |
| `mv a b` | Moves or renames a file |
| `rm file` | Deletes a file (there is no recycle bin) |
| `cat file` | Prints a file's contents |
| `nano file` | Opens a simple text editor (Ctrl+O saves, Ctrl+X exits) |

### Permissions
| Command | What it does |
|---------|--------------|
| `ls -l` output like `-rwxr-xr--` | r = read, w = write, x = execute, shown for owner, group, others |
| `chmod` | Changes who can read, write or run a file |
| `chown` | Changes who owns a file |
| `sudo` | Runs a command as the administrator |

### Installing software and services (Ubuntu)
| Command | What it does |
|---------|--------------|
| `sudo apt update` | Refreshes the list of available packages (installs nothing) |
| `sudo apt upgrade -y` | Upgrades installed packages (`-y` auto-answers yes) |
| `sudo apt install nodejs npm git -y` | Installs Node.js (runs JavaScript), npm (package manager) and Git |
| `sudo apt install docker.io -y` | Installs Docker |
| `node --version`, `git --version`, `docker --version` | Checks that a tool is installed |
| `sudo systemctl enable --now docker` | `systemctl` manages background services. `--now` starts Docker immediately, `enable` makes it start automatically on every boot |
| `sudo usermod -aG docker ubuntu` | Adds my user to the `docker` group so I can run Docker without `sudo` (`-a` = append, `-G` = group). Needs a fresh login to take effect |

### Git and GitHub
| Command | What it does |
|---------|--------------|
| `git init` | Turns a folder into a Git repository |
| `git status` | Shows what changed |
| `git add .` | Stages all changes |
| `git commit -m "message"` | Saves a snapshot with a message |
| `git branch -M main` | Names the branch `main` |
| `git remote add origin <url>` | Links the local repo to the GitHub repo |
| `git push -u origin main` | Uploads commits to GitHub |
| `git push` | Uploads new commits (after the first push) |
| `git clone <url>` | Downloads a full copy of a repo |
| `git pull` | Downloads the latest changes from GitHub |
| `git checkout -b name` | Creates and switches to a new branch |
| `git merge name` | Merges a branch into the current one |

### Node.js
| Command | What it does |
|---------|--------------|
| `npm install` | Reads `package.json` and downloads dependencies into `node_modules/` |
| `npm start` | Runs the `start` script in `package.json` (`node app.js`) |
| `Ctrl+C` | Stops a running program in the terminal |

### Docker
| Command | What it does |
|---------|--------------|
| `docker build -t project1 .` | Builds an image from the Dockerfile. `-t` names (tags) it, `.` means "use the current folder" |
| `docker run -d -p 3000:3000 --name project1 project1` | Creates and starts a container. `-d` = background, `-p server-port:container-port` = port mapping, `--name` = container name, the last word is the **image** to run |
| `docker ps` | Lists running containers |
| `docker ps -a` | Lists all containers, including stopped (Exited) ones |
| `docker logs project1` | Shows the container's output, useful for debugging |
| `docker stop project1` | Stops the container (it still exists) |
| `docker start project1` | Starts a stopped container again |
| `docker rm -f project1` | Force-removes a container and frees its name |
| `docker images` | Lists images on the machine |
| `docker rmi <image>` | Removes an image (the container using it must be removed first) |
| `docker login -u <username>` | Logs in to Docker Hub (the access token is the password) |
| `docker tag project1 <user>/project1:latest` | Gives an image a second name in the `username/repo:version` format that Docker Hub needs |
| `docker push <user>/project1:latest` | Uploads the image to Docker Hub |
| `docker pull <user>/project1:latest` | Downloads an image from Docker Hub |
| `docker logout` | Removes the saved login from the machine |

### Testing
| Command | What it does |
|---------|--------------|
| `curl http://localhost:3000` | Sends a request to the app from the same machine, to test if it is running |

---

## Problems I faced and how I solved them

### 1. The page would not load at the IP I was using
- **Symptom:** The browser could not reach the app using the IP from earlier.
- **Cause:** An EC2 instance gets a **new public IP every time it is stopped and started** (unless an Elastic IP is attached).
- **Fix:** Copied the current "Public IPv4 address" from the EC2 console each time I restarted the instance.
- **Lesson:** Never trust an old IP. For a stable address, use an Elastic IP or a domain name.

### 2. `curl localhost:3000` failed, even though the app seemed fine
- **Symptom:** `curl: (7) Failed to connect to localhost port 3000`.
- **Cause:** I ran curl in MobaXterm's **local terminal** (prompt `/home/mobaxterm`), which is my own Windows machine, not the server. Nothing runs on port 3000 there.
- **Fix:** Used the SSH session tab (prompt `ubuntu@ip-172-31-...`) instead. I can tell which machine I am on by reading the prompt.
- **Lesson:** `localhost` always means "the machine this terminal is running on". Check the prompt before debugging.

### 3. The app was not running after I restarted the instance
- **Symptom:** Connecting to the server worked, but the app was down.
- **Cause:** Stopping an instance kills every running process. **Files on disk survive; running programs do not.**
- **Fix:** Went back into the app folder and started it again (`cd ~/project1/app` then `npm start`).
- **Lesson:** An app started in a terminal stops when the terminal closes or the server restarts. Docker helps because a container keeps running without a terminal, and a restart policy (`--restart unless-stopped`) brings it back after a reboot.

### 4. The app was running but the browser still could not reach it
- **Symptom:** Terminal showed "App running on port 3000", but the browser timed out.
- **Cause:** The AWS **security group** (the server's firewall) only allowed ports 22 and 80, so traffic to port 3000 was blocked.
- **Fix:** EC2 console → instance → Security tab → security group → Edit inbound rules → Add rule (Custom TCP, port 3000, source Anywhere-IPv4) → Save rules.
- **Lesson:** If the app works locally on the server but not from outside, check the firewall first. I will remove this rule once Nginx serves the app on port 80.

### 5. `docker run` said "requires at least 1 argument"
- **Symptom:** `docker: 'docker run' requires at least 1 argument`. Typing `project1` on its own afterwards gave "command not found".
- **Cause:** I ran `docker run -d -p 3000:3000 --name project1` and left out the **image name** at the end. `--name project1` only names the container, so Docker did not know which image to run.
- **Fix:** `docker run -d -p 3000:3000 --name project1 project1` (the name appears twice: first the container's name, then the image).
- **Lesson:** The image is always the last required argument of `docker run`. A word typed alone on a line is treated by the shell as a program name.

### 6. "Container name already in use"
- **Symptom:** `Conflict. The container name "/project1" is already in use`.
- **Cause:** A container named `project1` already existed from an earlier run. In fact it was still running (`docker ps` showed "Up 11 hours").
- **Fix:** Checked with `docker ps -a`. To replace it, `docker rm -f project1` and then `docker run ...` again.
- **Lesson:** Container names must be unique. A container keeps running the image it was created from, so to deploy a new version I must remove the old container and run a new one.

### 7. `docker push` said "tag does not exist"
- **Symptom:** `tag does not exist: iamanandhakrishnanr/projet1:latest`.
- **Cause:** A typo. I tagged the image as `project1` but pushed `projet1` (missing "c"), so Docker looked for an image I never created.
- **Fix:** Re-ran the push with the exact name used in `docker tag`: `docker push iamanandhakrishnanr/project1:latest`.
- **Lesson:** The repository name in `docker push` must match the tag exactly. Reuse commands with the up arrow instead of retyping.

### Security note: Docker credential warning
- `docker login` printed a credential-store warning but still said "Login Succeeded". The token is stored unencrypted in `~/.docker/config.json` on the server.
- I use an **access token** (not my account password), never commit that file, and run `docker logout` when I am finished.

---

## Key concepts I understand now

- **SSH key pair:** the `.pem` file is the private key that proves who I am. It must never be shared or pushed to GitHub.
- **Security group:** AWS's firewall for an instance. Inbound rules decide which ports are open and to whom.
- **Ports:** 22 = SSH, 80 = HTTP, 3000 = my app.
- **`0.0.0.0` binding:** `app.listen(PORT, "0.0.0.0")` makes the app accept outside connections, not only local ones.
- **`package.json`:** lists dependencies and scripts, so anyone can rebuild the app with `npm install`.
- **Why `node_modules` is not in Git:** it is large and can be recreated from `package.json`.
- **Stop vs terminate:** stopping an instance keeps the disk but changes the public IP and kills running processes. Terminating deletes it.
- **Cost awareness:** keep unused instances stopped to stay within the free tier.
- **Image vs container vs Dockerfile:** the Dockerfile is the recipe, the image is the packaged result, and a container is a running instance of an image.
- **Port mapping (`-p server:container`):** the left number is the port the outside world uses on the server, the right number is the port the app listens on inside the container. The security group must allow the **left** number.
- **Why `systemctl enable`:** Docker runs as a background service. `enable` makes it start on boot, which a restart policy depends on.
- **Why the `docker` group:** by default only root can use Docker. Adding my user to the group removes the need for `sudo` on every command.
- **CMD vs ENTRYPOINT:** both set what runs when a container starts. ENTRYPOINT is the fixed program, CMD is the default command or arguments and is easy to override. This project uses `CMD ["node", "app.js"]`.
- **Volumes vs bind mounts:** container files are deleted when the container is removed. A **volume** is storage managed by Docker, best for persistent production data (databases, uploads). A **bind mount** maps a folder from the host, best for development (editing code live). This app stores no data, so it needs neither yet.
- **Docker Hub:** an online registry for images. Once an image is pushed, any server can `docker pull` it, which is what the CI/CD pipeline will do.

---

## Interview talking points

- *"Walk me through this project."* I built a Node.js app, pushed it to GitHub, launched an Ubuntu EC2 instance, connected over SSH, and deployed the app. I then containerized it with a Dockerfile, ran it as a container with port mapping, and pushed the image to Docker Hub. Next I automate build and deployment with GitHub Actions and put Nginx in front.
- *"What was the hardest bug?"* The app ran but was unreachable. I narrowed it down step by step: first checked the app on the server with `curl localhost`, which isolated the problem to the network layer, then found the security group blocked port 3000.
- *"What happens to your app when the server restarts?"* Started manually, it stops. Running it as a Docker container with `--restart unless-stopped`, plus Docker enabled with `systemctl enable`, brings it back automatically.
- *"How do you deploy a new version with Docker?"* Build a new image, push it to the registry, remove the old container and run a new one from the new image, because a container keeps using the image it was created from. Stage 4 automates exactly this.
- *"What is the difference between CMD and ENTRYPOINT?"* ENTRYPOINT is the fixed executable, CMD is the default command or arguments and is easy to override at `docker run`.
- *"Volume or bind mount?"* Volumes are managed by Docker and suit persistent production data. Bind mounts map a host folder and suit development.
- *"How do you keep secrets safe?"* `.gitignore` and `.dockerignore` exclude `*.pem` and `.env`. I log in to Docker Hub with an access token, not my password, and later deployment credentials go in GitHub Secrets.

---

## Remaining plan

### Stage 3: Docker (remaining)
- [x] Install Docker on the server
- [x] Write a `Dockerfile` and `.dockerignore`
- [x] Build the image (`docker build`) and run it (`docker run -p 3000:3000`)
- [x] Learn `docker ps`, `docker logs`, `docker stop`, `docker images`
- [x] Push the image to Docker Hub
- [ ] Pull the image from Docker Hub and run it (after removing the local copy)
- [ ] Use `--restart unless-stopped` and confirm the app survives an instance restart
- [ ] Practice the manual update workflow (change code, rebuild, push, replace container)

### Stage 4: CI/CD with GitHub Actions
- [ ] Create `.github/workflows/deploy.yml`
- [ ] On every push to `main`: build the image and push it to Docker Hub
- [ ] Store server details, the SSH key and Docker Hub credentials as GitHub Secrets
- [ ] Have the pipeline SSH into the server, pull the new image and restart the container

### Stage 5: Nginx reverse proxy
- [ ] Install Nginx on the server
- [ ] Forward traffic from port 80 to the app container
- [ ] Close port 3000 in the security group

## What comes next (future projects)

- **Terraform:** create the server with code instead of clicking in the console
- **Kubernetes:** run the containers on a cluster
- **Prometheus and Grafana:** monitor the app
- **Ansible:** automate server configuration

## Progress log

| Date | What I did |
|------|------------|
| 2026-11-25 | Created the repo and README, planned the project |
| 2026-11-26 | Launched EC2, connected with MobaXterm, learned Linux basics, built the Node.js app, pushed to GitHub, deployed on EC2, fixed IP, terminal and firewall problems, app live on port 3000 |
| 2026-11-28 | Installed Docker, wrote the Dockerfile, built the image, ran the app as a container, fixed `docker run` and name-conflict errors, created a Docker Hub token and pushed the image, fixed a typo in the push command |
