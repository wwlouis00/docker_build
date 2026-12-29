# Project template for engineering work

This repository is organized as a reusable engineering template for development inside a Docker container.
It is intended to support a real-world workflow with structured source folders, environment variables, reproducible builds, and CI-friendly commands.

## Directory layout

```text
.
├── Dockerfile
├── docker-compose.yml
├── Makefile
├── .env.example
├── .dockerignore
├── .devcontainer/
│   └── devcontainer.json
├── entrypoint.sh
├── requirements.txt
├── requirements-dev.txt
├── .github/workflows/ci.yml
├── README.md
├── src/
├── tests/
├── workspace/
└── .env
```

## Quick start

1. Copy the example environment file.

```bash
cp .env.example .env
```

2. Start the development environment.

```bash
make up
```

3. Open a shell inside the container.

```bash
make shell
```

4. Python dependencies are installed into the image at build time
   (`requirements.txt` for runtime, `requirements-dev.txt` for tools).
   After editing them, refresh with:

```bash
make install
```

5. Run tests and quality checks.

```bash
make test
make lint
make format
```

## Typical engineering workflow

```bash
make up
make shell
# work inside /home/wwlouis/project
# edit source files in src/ or tests/
exit
make logs
make down
```

## Recommended project conventions

- Use `src/` for application code
- Use `tests/` for automated tests
- Keep runtime configuration in `.env`
- Keep generated files outside the repo root or in `workspace/`
- Run `make lint` and `make test` before merging changes

## Dev Container support

A VS Code Dev Container configuration is included under `.devcontainer/devcontainer.json` for IDE workflows.

## Operational notes

- Container runs as a non-root user by default.
- The repository root is mounted into the container workspace for live editing.
- `workspace/` is reserved for local scratch or generated output.
- `HOST_WORKDIR` can point to a local folder on your machine.

## Production-oriented improvements applied

- Non-root runtime user
- Docker build caching friendly
- `.dockerignore` for cleaner image layers
- `.env` configuration support
- Makefile for standard developer commands
- Dev Container support for editor integration
- Python environment prepared for real project use

## Security notes

- The container runs as a non-root user and drops all Linux capabilities.
- Passwordless sudo is off by default. Set `ENABLE_SUDO=true` in `.env`
  only if you really need it, then run `make rebuild`.
- Port 8080 is bound to `127.0.0.1` only.
- `make clean` only removes this project's container and volumes;
  it never prunes other projects' Docker resources.
- CI (`.github/workflows/ci.yml`) builds the image and runs lint/tests
  on every push and pull request.

## Choosing the Ubuntu version

Pick interactively (writes `UBUNTU_VERSION` to `.env` and rebuilds):

```bash
make os
```

Or set it directly:

```bash
make up UBUNTU_VERSION=22.04
# or edit UBUNTU_VERSION in .env, then:
make rebuild
```

Supported examples: 20.04 (legacy), 22.04 LTS, 24.04 LTS (default), 25.04.
Note the bundled Python version changes with Ubuntu
(20.04: 3.8, 22.04: 3.10, 24.04: 3.12).

## Firmware toolchain (optional)

For embedded / SoC work, rebuild with ARM cross-compilers, gdb-multiarch,
ccache, device-tree-compiler and u-boot-tools:

```bash
make toolchain
# or set INSTALL_ARM_TOOLCHAIN=true in .env, then make rebuild
```

## Code quality

```bash
make check      # ruff + pytest inside the container
pre-commit install   # optional: run hooks on every commit
```
