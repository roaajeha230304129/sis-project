# Installation Guide — Student Information System (SIS)

## 1. Prerequisites
The following tools are required:
- Ubuntu 24.04 or a compatible Linux environment
- Docker Engine and Docker CLI
- Git
- Bash 4.0 or later
- ShellCheck

For native C++ builds and tests, install `g++`, `cmake`, `make`, `pkg-config`, and `libpqxx-dev`.

## 2. Clone the Repository
```bash
git clone https://github.com/roaajeha230304129/sis-project.git
cd sis-project
```

## 3. Configure Environment Variables
Create a local environment file:
```bash
cp .env.example .env
```

Edit `.env` and set a strong database password. The default configuration keys are:
```env
POSTGRES_USER=sisuser
POSTGRES_PASSWORD=CHANGE_ME_TO_A_STRONG_PASSWORD
POSTGRES_DB=sisdb
POSTGRES_HOST=sis-postgres
POSTGRES_PORT=5432
POSTGRES_CONTAINER=sis-postgres
APP_CONTAINER=sis-app
APP_IMAGE=roaajeha230304129/sis-project-app:latest
NETWORK_NAME=sis-network
VOLUME_NAME=sis-data
```

Keep `.env` private and do not commit it. Only `.env.example` should be tracked by Git.

## 4. Set Script Permissions
```bash
chmod +x scripts/*.sh tests/*.sh
```

## 5. Start the System
```bash
./scripts/start.sh
```

The script creates the Docker network and named volume if needed, starts the PostgreSQL container, waits for the database health check, builds the C++ image, and starts the application container.

Check the system:
```bash
./scripts/status.sh
```

## 6. Build and Run Unit Tests (Optional)
Install the native C++ dependencies, then run:
```bash
sudo apt-get update
sudo apt-get install -y g++ cmake make pkg-config libpqxx-dev
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

## 7. Run Integration Tests
With the system started and the application image configured in `.env`:
```bash
./tests/integration_tests.sh
```

## 8. Stop the System
```bash
./scripts/stop.sh
```

The stop script preserves the named database volume. To permanently delete the database and all stored records, use `./scripts/reset.sh` and confirm the prompt. This operation is destructive.

## Troubleshooting
Ensure Docker daemon is running before executing `./scripts/start.sh`.

## Verified Environment
Tested on Ubuntu 24.04 LTS with Docker Engine 27+ and PostgreSQL 16 Alpine.

## Script Linting
Run `shellcheck scripts/*.sh tests/*.sh` after modifying any Bash script.
