# Run tests support logic used by action.yml - sourced rather than executed

# Exits with a non-zero status and an error message if any of the inputs are invalid
# Call this as a plain command, as it exits the calling shell
# $1 - phpunit_suite input
# $2 - endtoend_suite input
# $3 - endtoend_config input
# $4 - endtoend_tags input
validate_inputs() {
    local PHPUNIT_SUITE=$1
    local ENDTOEND_SUITE=$2
    local ENDTOEND_CONFIG=$3
    local ENDTOEND_TAGS=$4
    if ! [[ "$PHPUNIT_SUITE" =~ ^[a-zA-Z0-9_\-]*$ ]]; then
      echo "Invalid input for phpunit_suite"
      exit 1
    fi
    if ! [[ "$ENDTOEND_SUITE" =~ ^[a-zA-Z0-9_\-]*$ ]]; then
      echo "Invalid input for endtoend_suite"
      exit 1
    fi
    if ! [[ "$ENDTOEND_CONFIG" =~ ^[a-zA-Z0-9_\./\-]*$ ]]; then
      echo "Invalid input for endtoend_config"
      exit 1
    fi
    if ! [[ "$ENDTOEND_TAGS" =~ ^[a-zA-Z0-9,]*$ ]]; then
      echo "Invalid input for endtoend_tags"
      exit 1
    fi
}

# Prints the options to pass to phpunit
# $1 - initial options e.g. --colors=always
# $2 - PHPUnit major version e.g. 11
# $3 - PHPUnit minor version e.g. 3
# $4 - PHPUnit patch version e.g. 3
# $5 - phpunit_suite input
# $6 - phpunit_fail_on_warning input, true or false
phpunit_options() {
    local PHPUNIT_OPTIONS=$1
    local MAJOR=$2
    local MINOR=$3
    local PATCH=$4
    local PHPUNIT_SUITE=$5
    local PHPUNIT_FAIL_ON_WARNING=$6
    local INT_VERSION
    INT_VERSION=$(( $MAJOR * 10000 + $MINOR * 100 + $PATCH ))
    if (( "$INT_VERSION" < 100000 )); then
      # --verbose option removed in PHPUnit 10, as it's now always verbose
      PHPUNIT_OPTIONS="$PHPUNIT_OPTIONS --verbose"
    fi
    # --display-phpunit-deprecations option added in PHPUnit 11.3.3
    # deprecations will display by default in PHPUnit <= 11.3.2
    if (( "$INT_VERSION" >= 110303 )); then
      PHPUNIT_OPTIONS="$PHPUNIT_OPTIONS --display-phpunit-deprecations"
    fi
    if [[ "$PHPUNIT_SUITE" != "all" ]] && [[ "$PHPUNIT_SUITE" != "" ]]; then
      PHPUNIT_OPTIONS="$PHPUNIT_OPTIONS --testsuite "$PHPUNIT_SUITE""
    fi
    if [[ "$PHPUNIT_FAIL_ON_WARNING" == "true" ]]; then
      PHPUNIT_OPTIONS="$PHPUNIT_OPTIONS --fail-on-warning"
    fi
    # --exclude-filter added in PHPUnit 11
    if (( "$INT_VERSION" >= 110300 )); then
      # Special filtering for silverstripe/framework testsuites
      if [[ "$PHPUNIT_SUITE" == "framework-orm" ]]; then
        PHPUNIT_OPTIONS="$PHPUNIT_OPTIONS --filter /ORM/"
      fi
      if [[ "$PHPUNIT_SUITE" == "framework-core" ]]; then
        PHPUNIT_OPTIONS="$PHPUNIT_OPTIONS --exclude-filter /ORM/"
      fi
    fi
    echo "$PHPUNIT_OPTIONS"
}
