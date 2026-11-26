# Project 1: Deploy a Node.js Web App on AWS EC2 with Docker and CI/CD

A beginner DevOps project. I am learning DevOps by building the full loop in miniature:

**Code → Git/GitHub → Linux server (AWS EC2) → Docker → CI/CD → Nginx → live URL**

The app itself is tiny (a "Hello World" page). The goal is to learn the pipeline around it.

**Repo:** https://github.com/AnanadhakrishnanR/project1

---

## Status

| Stage | Topic | Status |
|-------|-------|--------|
| 1 | Linux basics and a cloud server (AWS EC2) | Done |
| 2 | App + Git/GitHub, running it on the server | Done |
| 3 | Docker | Not started |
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
                                                    node app.js (port 3000)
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

### Project structure

```
project1/
├── app/
│   ├── app.js            # the Express web app
│   └── package.json      # dependencies + start script
├── .gitignore
└── README.md
```

(PyCharm also created a `.venv/` folder. It is a Python virtual environment that this Node.js project does not use. It is listed in `.gitignore` and not pushed.)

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

### Installing software (Ubuntu)
| Command | What it does |
|---------|--------------|
| `sudo apt update` | Refreshes the list of available packages (installs nothing) |
| `sudo apt upgrade -y` | Upgrades installed packages (`-y` auto-answers yes) |
| `sudo apt install nodejs npm git -y` | Installs Node.js (runs JavaScript), npm (package manager) and Git |
| `node --version`, `git --version` | Checks that a tool is installed |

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
- **Lesson:** An app started in a terminal stops when the terminal closes or the server restarts. This is why we use Docker (with a restart policy) and later a process manager or CI/CD.

### 4. The app was running but the browser still could not reach it
- **Symptom:** Terminal showed "App running on port 3000", but the browser timed out.
- **Cause:** The AWS **security group** (the server's firewall) only allowed ports 22 and 80, so traffic to port 3000 was blocked.
- **Fix:** EC2 console → instance → Security tab → security group → Edit inbound rules → Add rule (Custom TCP, port 3000, source Anywhere-IPv4) → Save rules.
- **Lesson:** If the app works locally on the server but not from outside, check the firewall first. I will remove this rule once Nginx serves the app on port 80.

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

---

## Interview talking points

- *"Walk me through this project."* I built a Node.js app, pushed it to GitHub, launched an Ubuntu EC2 instance, connected over SSH, cloned the repo, installed dependencies, opened port 3000 in the security group, and served the app publicly. Next I containerize it with Docker and automate deployment with GitHub Actions.
- *"What was the hardest bug?"* The app ran but was unreachable. I narrowed it down step by step: first checked the app on the server with `curl localhost`, which isolated the problem to the network layer, then found the security group blocked port 3000.
- *"What happens to your app when the server restarts?"* It stops, because it was started manually in a terminal. The fix is to run it as a Docker container with a restart policy.
- *"How do you keep secrets safe?"* `.gitignore` excludes `*.pem` and `.env`. Later, deployment credentials go in GitHub Secrets.

---

## Remaining plan

### Stage 3: Docker
- [ ] Install Docker locally and on the server
- [ ] Write a `Dockerfile` for the app
- [ ] Build the image (`docker build`) and run it (`docker run -p 3000:3000`)
- [ ] Push the image to Docker Hub or GitHub Container Registry
- [ ] Use a restart policy so the app survives reboots
- [ ] Learn `docker ps`, `docker logs`, `docker stop`, `docker images`

### Stage 4: CI/CD with GitHub Actions
- [ ] Create `.github/workflows/deploy.yml`
- [ ] On every push to `main`: build the image and push it to the registry
- [ ] Store server details and the SSH key as GitHub Secrets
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
