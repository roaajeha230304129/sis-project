# Installation Guide — Student Information System (SIS)

## 1. Prerequisites
Ensure the following tools are installed on your Ubuntu environment:
* **Docker** (Engine & CLI)
* **Git**
* **Bash** (v4.0 or higher)
* **ShellCheck** (for script validation)
* *(Optional for local builds)* `g++`, `cmake`, `make`, `pkg-config`, `libpqxx-dev`

## 2. Clone the Repository
```bash
git clone https://github.com
cd sis-project
```

## 3. Environment Configuration
Copy the example environment file to `.env` and configure your database credentials and Docker Hub image name:
```bash
cp .env.example .env
```

Edit `.env` with your values:
```env
POSTGRES_USER=sis_user
POSTGRES_PASSWORD=your_secure_password
POSTGRES_DB=sis_db
POSTGRES_HOST=sis-postgres
POSTGRES_PORT=5432
NETWORK_NAME=sis-network
VOLUME_NAME=sis-data
POSTGRES_CONTAINER=sis-postgres
APP_CONTAINER=sis-app
APP_IMAGE=roaajeha230304129/sis-project-app:latest
```

## 4. Grant Script Permissions
Make all orchestration and test scripts executable:
```bash
chmod +x scripts/*.sh tests/*.sh
```

## 5. Build and Start the System
Run the main orchestration script to create the Docker network (`sis-network`), persistent volume (`sis-data`), start PostgreSQL, wait for database readiness, and build the C++ application image:
```bash
./scripts/start.sh
```

## 6. Local C++ Build & Unit Tests (Optional)
To compile and run unit tests directly on the host machine:
```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```
