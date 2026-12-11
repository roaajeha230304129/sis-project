#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="sis-project-app:dev"
TEST_ID=990010
TEST_EMAIL="integration990010@example.edu"
UPDATED_EMAIL="updated990010@example.edu"

cd "$ROOT_DIR"

run_sis() {
    if [[ "${SIS_TEST_MODE:-docker}" == "direct" ]]; then
        "$ROOT_DIR/build/sis" "$@"
    else
        docker run --rm \
            --network sis-network \
            --env-file .env \
            --entrypoint ./build/sis \
            "$IMAGE" "$@"
    fi
}

cleanup() {
    run_sis delete --id "$TEST_ID" >/dev/null 2>&1 || true
    run_sis delete --id 990011 >/dev/null 2>&1 || true
}

trap cleanup EXIT

PASSED=0
FAILED=0

pass() {
    PASSED=$((PASSED + 1))
    echo "[PASS] $1"
}

fail() {
    FAILED=$((FAILED + 1))
    echo "[FAIL] $1"
}

expect_failure() {
    description="$1"
    shift

    if run_sis "$@" >/dev/null 2>&1; then
        fail "$description"
    else
        pass "$description"
    fi
}

echo "======================================"
echo " SIS INTEGRATION TESTS"
echo "======================================"

# 1. Add a valid student.
if run_sis add --id "$TEST_ID" \
    --name "Integration" \
    --surname "Student" \
    --dept "CSE" \
    --email "$TEST_EMAIL" >/dev/null 2>&1; then
    pass "Add a valid student"
else
    fail "Add a valid student"
    exit 1
fi

# 2. Check that the student appears in the list.
if run_sis list 2>&1 | grep -Fq "$TEST_EMAIL"; then
    pass "List includes the added student"
else
    fail "List includes the added student"
fi

# 3. Update the student.
if run_sis update --id "$TEST_ID" \
    --name "UpdatedIntegration" \
    --email "$UPDATED_EMAIL" >/dev/null 2>&1; then
    pass "Update an existing student"
else
    fail "Update an existing student"
fi

# 4. Verify the updated data.
if run_sis list 2>&1 | grep -Fq "$UPDATED_EMAIL"; then
    pass "Updated data is stored"
else
    fail "Updated data is stored"
fi

# 5. Reject duplicate student ID.
expect_failure "Reject duplicate student ID" \
    add --id "$TEST_ID" \
    --name "Duplicate" --surname "Student" \
    --dept "CSE" --email "duplicate990010@example.edu"

# 6. Reject duplicate email.
expect_failure "Reject duplicate email" \
    add --id 990011 \
    --name "Duplicate" --surname "Email" \
    --dept "CSE" --email "$UPDATED_EMAIL"

# 7. Reject invalid email.
expect_failure "Reject invalid email" \
    add --id 990012 \
    --name "Invalid" --surname "Email" \
    --dept "CSE" --email "not-an-email"

# 8. Reject invalid ID.
expect_failure "Reject invalid student ID" \
    add --id abc \
    --name "Invalid" --surname "ID" \
    --dept "CSE" --email "invalidid@example.edu"

# 9. Reject missing required field.
expect_failure "Reject missing required field" \
    add --id 990013 \
    --name "Missing" \
    --dept "CSE" --email "missingfield@example.edu"

# 10. Delete the student.
if run_sis delete --id "$TEST_ID" >/dev/null 2>&1; then
    pass "Delete an existing student"
else
    fail "Delete an existing student"
fi

# 11. Verify that the deleted student is absent.
if run_sis list 2>&1 | grep -Fq "$UPDATED_EMAIL"; then
    fail "Deleted student is absent from the list"
else
    pass "Deleted student is absent from the list"
fi

echo
echo "======================================"
echo " PASSED: $PASSED"
echo " FAILED: $FAILED"
echo "======================================"

if [[ "$FAILED" -ne 0 ]]; then
    exit 1
fi
