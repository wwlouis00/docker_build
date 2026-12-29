IMAGE_NAME ?= wwlouis-engineering-template:latest
CONTAINER_NAME ?= wwlouis-engineering
HOST_WORKDIR ?= ./workspace
HOST_PORT ?= 8080
UBUNTU_VERSION ?= 24.04
export UBUNTU_VERSION
PYTHON ?= python3

.PHONY: up down rebuild logs shell install test lint format check clean os toolchain size help

help:
	@echo "Available commands:"
	@echo "  make os        Pick Ubuntu version interactively and rebuild"
	@echo "  make toolchain Rebuild with ARM cross-compilers (firmware)"
	@echo "  make size      Show image size"
	@echo "  make up        Start the dev container (UBUNTU_VERSION=$(UBUNTU_VERSION))"
	@echo "  make down      Stop and remove the container"
	@echo "  make rebuild   Rebuild the image"
	@echo "  make logs      Show container logs"
	@echo "  make shell     Open bash in the container"
	@echo "  make install   Install Python dependencies"
	@echo "  make test      Run tests"
	@echo "  make lint      Run lint checks"
	@echo "  make format    Format Python files"
	@echo "  make check     Run lint and tests"
	@echo "  make clean     Remove this project container and volumes"

up:
	@mkdir -p $(HOST_WORKDIR)
	docker compose up -d --build

rebuild:
	@mkdir -p $(HOST_WORKDIR)
	docker compose build --no-cache
	docker compose up -d

down:
	docker compose down

logs:
	docker compose logs -f

shell:
	docker compose exec app /bin/bash

install:
	docker compose exec app /bin/bash -lc "python3 -m pip install -r requirements-dev.txt"

test:
	docker compose exec app /bin/bash -lc "if [ -n \"$$(find tests -name 'test_*.py' -print -quit 2>/dev/null)\" ]; then pytest -q; else echo 'No tests yet, skipping pytest.'; fi"

lint:
	docker compose exec app ruff check .

format:
	docker compose exec app black .

# Only removes this project's container/volumes. It deliberately does NOT
# run `docker system prune`, which would delete other projects' resources.
clean:
	docker compose down --volumes --remove-orphans

check: lint test

os:
	@bash scripts/select-os.sh

toolchain:
	@mkdir -p $(HOST_WORKDIR)
	INSTALL_ARM_TOOLCHAIN=true docker compose up -d --build
	docker compose exec app bash -lc "arm-none-eabi-gcc --version | head -1; aarch64-linux-gnu-gcc --version | head -1"

size:
	docker image ls $(IMAGE_NAME)
