bats_require_minimum_version 1.7.0

setup() {
    # GitHub Actions runs bash steps with -o pipefail
    set -o pipefail
    source "$BATS_TEST_DIRNAME/../funcs.sh"
}

# validate_inputs

@test "validate_inputs accepts valid inputs" {
    run validate_inputs framework-orm root vendor/silverstripe/admin/behat.yml gridfield,lorem
    [ "$status" -eq 0 ]
    [ "$output" = "" ]
}

@test "validate_inputs accepts empty inputs" {
    run validate_inputs "" "" "" ""
    [ "$status" -eq 0 ]
    [ "$output" = "" ]
}

@test "validate_inputs rejects an invalid phpunit_suite" {
    run validate_inputs "a b" "" "" ""
    [ "$status" -eq 1 ]
    [ "$output" = "Invalid input for phpunit_suite" ]
}

@test "validate_inputs rejects an invalid endtoend_suite" {
    run validate_inputs "" "x;y" "" ""
    [ "$status" -eq 1 ]
    [ "$output" = "Invalid input for endtoend_suite" ]
}

@test "validate_inputs rejects an invalid endtoend_config" {
    run validate_inputs "" "" "behat yml" ""
    [ "$status" -eq 1 ]
    [ "$output" = "Invalid input for endtoend_config" ]
}

@test "validate_inputs rejects an invalid endtoend_tags" {
    run validate_inputs "" "" "" "a-b"
    [ "$status" -eq 1 ]
    [ "$output" = "Invalid input for endtoend_tags" ]
}

@test "validate_inputs stops at the first invalid input" {
    run validate_inputs "a b" "" "" "a-b"
    [ "$status" -eq 1 ]
    [ "$output" = "Invalid input for phpunit_suite" ]
}

# phpunit_options

@test "phpunit_options adds --verbose before PHPUnit 10" {
    run phpunit_options --colors=always 9 6 19 "" false
    [ "$status" -eq 0 ]
    [ "$output" = "--colors=always --verbose" ]
}

@test "phpunit_options adds nothing for PHPUnit 10 and the all suite" {
    run phpunit_options --colors=always 10 5 0 all false
    [ "$status" -eq 0 ]
    [ "$output" = "--colors=always" ]
}

@test "phpunit_options from PHPUnit 11.3.3 with framework-orm and fail on warning" {
    run phpunit_options --colors=always 11 3 3 framework-orm true
    [ "$status" -eq 0 ]
    [ "$output" = "--colors=always --display-phpunit-deprecations --testsuite framework-orm --fail-on-warning --filter /ORM/" ]
}

@test "phpunit_options for PHPUnit 11.3.2 with framework-core" {
    run phpunit_options --colors=always 11 3 2 framework-core false
    [ "$status" -eq 0 ]
    [ "$output" = "--colors=always --testsuite framework-core --exclude-filter /ORM/" ]
}

@test "phpunit_options does not filter framework-orm before PHPUnit 11.3" {
    run phpunit_options --colors=always 11 2 9 framework-orm false
    [ "$status" -eq 0 ]
    [ "$output" = "--colors=always --testsuite framework-orm" ]
}

@test "phpunit_options for PHPUnit 12 with another suite" {
    run phpunit_options --colors=always 12 0 0 mysuite false
    [ "$status" -eq 0 ]
    [ "$output" = "--colors=always --display-phpunit-deprecations --testsuite mysuite" ]
}
