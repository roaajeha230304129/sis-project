# User Manual — Student Information System (SIS)

## 1. Overview
The Student Information System is a C++17 command-line application backed by PostgreSQL. It supports student record creation, listing, updating, and deletion.

Each record contains:
- Student ID
- Name
- Surname
- Department
- Email address

## 2. Start and Manage the System
Run these commands from the repository root.

Start the database and application containers:
```bash
./scripts/start.sh
```

Check container, network, volume, and image status:
```bash
./scripts/status.sh
```

Stop the containers and remove the network while preserving database data:
```bash
./scripts/stop.sh
```

Remove containers, network, and database volume after explicit confirmation:
```bash
./scripts/reset.sh
```

**Warning:** Reset permanently deletes all student records stored in the named volume.

Publish the `latest` and `v1.0` Docker Hub tags:
```bash
./scripts/push.sh
```

## 3. Run the CLI
The application container remains running after startup. Use `docker exec` to run SIS commands.

Display command help:
```bash
docker exec sis-app ./build/sis --help
```

### Add a Student
```bash
docker exec sis-app ./build/sis add \
  --id 1001 \
  --name Alex \
  --surname Morgan \
  --dept CSE \
  --email alex.morgan@example.edu
```

### List Students
```bash
docker exec sis-app ./build/sis list
```

### Update a Student
Only the fields supplied in the command are updated:
```bash
docker exec sis-app ./build/sis update \
  --id 1001 \
  --email alex.updated@example.edu
```

### Delete a Student
```bash
docker exec sis-app ./build/sis delete --id 1001
```

## 4. Input Validation and Error Handling
- Student IDs must be positive integers and unique.
- Names, surnames, and departments must contain between 1 and 100 characters.
- Email addresses must pass format validation, be no longer than 254 characters, and be unique.
- Add operations require all student fields.
- Update operations require an ID and at least one field to update.
- Invalid input and database errors are reported to standard error.
- Database write operations use transactions and commit only after successful execution.

## 5. Testing
Run unit tests after building the project:
```bash
ctest --test-dir build --output-on-failure
```

Run integration tests after starting the Docker services:
```bash
./tests/integration_tests.sh
```

## Exit Codes
The CLI returns `0` on success and non-zero values on validation or database errors.

### Checking Logs
Use `docker logs sis-postgres` to inspect PostgreSQL startup logs.

## Input Constraints
Student ID must be a positive integer and email must follow standard `user@domain` format.
