# User Manual — Student Information System (SIS)

## 1. Overview
The Student Information System (SIS) is a command-line (CLI) C++ application backed by PostgreSQL and orchestrated with Docker and Bash scripts.

## 2. Orchestration Scripts
Run all scripts from the root directory of the repository:

* **Start System & Build Image:**
  ```bash
  ./scripts/start.sh
  ```
* **Check System Status (Containers, Network, Volume, Image):**
  ```bash
  ./scripts/status.sh
  ```
* **Stop Containers & Network (Preserves Database Volume):**
  ```bash
  ./scripts/stop.sh
  ```
* **Full Reset (Removes Containers, Network, and Volume):**
  ```bash
  ./scripts/reset.sh
  ```
* **Push Application Image to Docker Hub:**
  ```bash
  ./scripts/push.sh
  ```

## 3. CLI Usage & CRUD Operations
You can execute CRUD operations inside the Docker network using the built application container:

### Add a Student
```bash
docker run --rm --network sis-network --env-file .env roaajeha230304129/sis-project-app:latest \
  ./build/sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@school.edu
```

### List All Students
```bash
docker run --rm --network sis-network --env-file .env roaajeha230304129/sis-project-app:latest \
  ./build/sis list
```

### Update a Student
```bash
docker run --rm --network sis-network --env-file .env roaajeha230304129/sis-project-app:latest \
  ./build/sis update --id 1001 --email ali.yilmaz@school.edu
```

### Delete a Student
```bash
docker run --rm --network sis-network --env-file .env roaajeha230304129/sis-project-app:latest \
  ./build/sis delete --id 1001
```

## 4. Input Validation & Error Handling
* **Student ID:** Must be a positive integer and unique in the database.
* **Email:** Must follow a valid email format (`user@domain.com`) and be unique.
* **Required Fields:** `id`, `name`, `surname`, `department`, and `email` cannot be empty during insertion.
* **Transactions:** All database modifications use `libpqxx` transactions (`commit`/`rollback`) to ensure data integrity.

## 5. Running Tests
* **Unit Tests:**
  ```bash
  ctest --test-dir build --output-on-failure
  ```
* **Integration Tests:**
  ```bash
  ./tests/integration_tests.sh
  ```
