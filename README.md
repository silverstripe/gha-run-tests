# GitHub Action - Run tests
Run Silverstripe CI matrix tests

Only intended to be used within [gha-ci](https://github.com/silverstripe/gha-ci). The inputs all come from the matrix generated as a part of that workflow.

GitHub job permissions required: `none`

## Running the bats tests

The run tests support logic in `funcs.sh` is tested with [bats](https://github.com/bats-core/bats-core) 1.7 or newer.

```bash
bats tests/funcs.bats
```
