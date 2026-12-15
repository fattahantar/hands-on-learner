# Tests

`smoke.sh` checks that the environment is up and that each lab's `verify.sh` passes.

```bash
./tests/smoke.sh
```

It exits non-zero on the first failure. Run it after `./infra/setup.sh`.
