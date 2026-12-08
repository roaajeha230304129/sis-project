# Student Information System (SIS)

## Student
* **Name:** Roaa Jeha
* **Student ID:** 230304129

## Links
* **GitHub:** https://github.com/roaajeha230304129/sis-project
* **Docker Hub:** https://hub.docker.com/r/roaajeha230304129/sis-project-app


## Project Overview
This project is a containerized Student Information System (SIS) built with C++ and PostgreSQL, automated using Bash orchestration scripts and Docker.

## Technologies Used
* **Language:** C++ (C++17), CMake
* **Database:** PostgreSQL 16 (Alpine)
* **Containerization:** Docker
* **Automation & Linting:** Bash, ShellCheck

## Project Structure
```text
sis-project/
├── Dockerfile
├── .dockerignore
├── .env.example
├── CMakeLists.txt
├── README.md
├── src/
│   └── main.cpp
└── scripts/
    ├── start.sh
    ├── stop.sh
    ├── reset.sh
    ├── status.sh
    └── push.sh
```

## Docker Architecture
The system runs two isolated containers (`sis-postgres` and `sis-app`) connected via a custom bridge network (`sis-network`). Persistent database storage is maintained through a Docker named volume (`sis-data`).

## Environment Configuration
Copy the example environment file and configure your credentials before running the project:
```bash
cp .env.example .env
```

## Installation
1. Clone the repository:
   ```bash
   git clone https://github.com
   cd sis-project
   ```
2. Grant execution permissions to the scripts:
   ```bash
   chmod +x scripts/*.sh
   ```

## How to Run
Start the database, build the C++ image, and run the application using the main orchestration script:
```bash
./scripts/start.sh
```

## Bash Scripts
* `scripts/start.sh`: Creates network/volume, starts PostgreSQL, waits for readiness, builds the C++ image, and runs the app.
* `scripts/stop.sh`: Stops and removes containers and the network while preserving database volume data.
* `scripts/reset.sh`: Removes all containers, network, and the persistent volume for a clean reset.
* `scripts/status.sh`: Displays the current status of containers, network, volume, and images.
* `scripts/push.sh`: Pushes the built application image to Docker Hub.

## Docker Hub Image
* **Repository URL:** https://hub.docker.com/r/roaajeha230304129/sis-project-app

* **Pull Command:**
  ```bash
  docker pull roaajeha230304129/sis-project-app:latest
  ```

## Current Features and Limitations
* **Current Features:** Full idempotent Docker orchestration, persistent PostgreSQL storage, automated readiness checks, and a containerized C++ application skeleton.
* **Limitations:** The C++ application currently validates environment configuration and serves as a startup skeleton; full CRUD database operations are planned for upcoming milestones.
