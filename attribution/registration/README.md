# Per-Pass Attribution Registration

`REGISTRATION.md` is this experiment's pre-registration: for each registered kernel × pipeline pair, the
predicted sign of each transformation pass's effect on three measures, recorded before any registered run.
Registered runs record its SHA-256 so that registered predictions remain immutable and auditable.
[`GLOSSARY.md`](../../deps/mlir-memattr/GLOSSARY.md) defines the core instrument vocabulary. Verify the digest
from this directory with `shasum -a 256 -c`:

```
bf2a5c22f89f4e342b3741e18323c14d1bf38ae14ab8e97d4b54914ec76fd113  REGISTRATION.md
```
