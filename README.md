# FIJI

FIJI is an IDE-native, contract-driven harness for AI-assisted story delivery.

The current foundation has no runtime dependencies beyond Bash 3.2-compatible shell, standard POSIX utilities, and git.

## Validate The Source

```sh
bash tools/validate
```

## Install Into A Project

```sh
bash tools/install --target /path/to/project
bash /path/to/project/_fiji/tools/validate --target /path/to/project
```

Installation copies a gitignored snapshot to `_fiji/`, projects generated IDE artifacts, seeds project-owned policy under `docs/fiji/` without overwriting existing files, and prepares `_plans/fiji-work-items/` for committed active work items.

## Run The Foundation Test

```sh
bash test/test-projection.sh
```

FIJI agents and skills are independently maintained. Conceptual or substantial BMAD influences are recorded per artifact in `_config/provenance.tsv`, with the applicable upstream notice retained under `LICENSES/`.

## License

FIJI is licensed under the [MIT License](LICENSE). Copied or substantially derived BMAD material also retains the upstream notice in [LICENSES/BMAD-METHOD-MIT.txt](LICENSES/BMAD-METHOD-MIT.txt).
