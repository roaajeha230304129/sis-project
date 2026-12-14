# Student Information System (SIS)

## Student Information
- **Name:** Roaa Jeha
- **Student ID:** 230304129

## Project Links
- **GitHub:** https://github.com/roaajeha230304129/sis-project
- **Docker Hub:** https://hub.docker.com/r/roaajeha230304129/sis-project-app

## Project Overview
The Student Information System (SIS) is a command-line application written in C++17. It stores student records in PostgreSQL and uses Docker containers, Bash orchestration scripts, and GitHub Actions for deployment and automation.

Each student record contains an ID, name, surname, department, and email address. The application supports adding, listing, updating, and deleting student records.

## Features
- Create, read, update, and delete student records.
- PostgreSQL integration through `libpqxx` and parameterized SQL queries.
- Transaction handling for database modifications.
- Input validation for IDs, text fields, and email addresses.
- Exception handling and application logging.
- Dockerized application and PostgreSQL services on a custom bridge network.
- Persistent database storage through a named Docker volume.
- Bash scripts for starting, stopping, checking, resetting, and publishing the system.
- Unit tests, integration tests, and GitHub Actions CI.

## Technologies
- C++17
- PostgreSQL 16
- libpqxx
- CMake
- Docker
- Bash and ShellCheck
- GitHub Actions

## Project Structure
```text
sis-project/
├── .github/workflows/ci.yml
├── include/
│   ├── database.hpp
│   ├── student.hpp
│   └── validation.hpp
├── scripts/
│   ├── start.sh
│   ├── stop.sh
│   ├── reset.sh
│   ├── status.sh
│   └── push.sh
├── src/
│   ├── database.cpp
│   └── main.cpp
├── tests/
│   ├── integration_tests.sh
│   └── unit_tests.cpp
├── .dockerignore
├── .env.example
├── .gitignore
├── CMakeLists.txt
├── Dockerfile
├── INSTALL.md
├── MANUAL.md
└── README.md
```

## Docker Architecture
The application uses two containers connected to a private user-defined bridge network:
- `sis-postgres`: PostgreSQL database container.
- `sis-app`: C++ application container.

The PostgreSQL data directory is mounted to the named volume `sis-data`, so database records persist when containers are stopped or removed. The `start.sh` script creates the network and volume when they do not already exist and waits for PostgreSQL readiness before starting the application container.

## Installation and Configuration
See [INSTALL.md](INSTALL.md) for prerequisites and setup instructions.

Copy the example environment file and set a strong local database password:
```bash
cp .env.example .env
```

Do not commit `.env`. The repository includes `.env.example` as a safe configuration template.

## Starting the System
```bash
chmod +x scripts/*.sh tests/*.sh
./scripts/start.sh
```

Check the container, network, volume, and image status:
```bash
./scripts/status.sh
```

## Command-Line Usage
Run commands inside the running application container with `docker exec`.

Show help:
```bash
docker exec sis-app ./build/sis --help
```

Add a student:
```bash
docker exec sis-app ./build/sis add \
  --id 1001 --name Alex --surname Morgan \
  --dept CSE --email alex.morgan@example.edu
```

List students:
```bash
docker exec sis-app ./build/sis list
```

Update a student:
```bash
docker exec sis-app ./build/sis update \
  --id 1001 --email alex.updated@example.edu
```

Delete a student:
```bash
docker exec sis-app ./build/sis delete --id 1001
```

## Bash Scripts
| Script | Purpose |
|---|---|
| `scripts/start.sh` | Creates the network and volume if needed, starts PostgreSQL, waits for readiness, builds the image, and starts the application container. |
| `scripts/stop.sh` | Removes the application and PostgreSQL containers and the network while preserving the database volume. |
| `scripts/reset.sh` | Removes containers, network, and database volume after explicit confirmation. This permanently deletes stored database data. |
| `scripts/status.sh` | Displays container, network, volume, and image status. |
| `scripts/push.sh` | Tags and pushes both `latest` and `v1.0` images to Docker Hub. |

## Testing
Build and run unit tests on a machine with the C++ dependencies installed:
```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

For Docker-based integration tests, first configure `.env`, then start PostgreSQL and build the application image:
```bash
./scripts/start.sh
./tests/integration_tests.sh
```

The integration test script uses the configured `APP_IMAGE` and `NETWORK_NAME` values in `.env`. GitHub Actions runs integration tests directly against its PostgreSQL service.

## Docker Hub
- **Repository:** https://hub.docker.com/r/roaajeha230304129/sis-project-app
- **Pull latest:**
  ```bash
  docker pull roaajeha230304129/sis-project-app:latest
  ```
- **Pull v1.0:**
  ```bash
  docker pull roaajeha230304129/sis-project-app:v1.0
  ```

After authenticating with Docker Hub and building the image, publish both tags with:
```bash
./scripts/push.sh
```

## Continuous Integration
The GitHub Actions workflow runs ShellCheck, configures and builds the C++ project, runs unit and PostgreSQL-backed integration tests, and builds the Docker image on pushes to `main`, `develop`, and feature branches and on pull requests targeting `main` or `develop`.

## Security Note
Never commit the `.env` file containing production database credentials.

## Database Backup
You can dump the database anytime using `docker exec sis-postgres pg_dump -U sis_user sis_db > backup.sql`.

## Release Status
Version `v1.0` is tagged and published on Docker Hub.
