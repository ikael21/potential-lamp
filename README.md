
# Teyca Task

## Prerequisites

You need the following software to be installed on your system:

- [Docker](https://docs.docker.com/get-docker/)
- [Docker Compose](https://docs.docker.com/compose/)
- [Git](https://gitlab.com/help/topics/git/index.md)

## Getting Started

- Clone repo
- Build application container

```bash
make app-build
```

- Run application (app's running on `localhost:4567`)

```bash
make app
```

## Useful commands

- Go to container shell

```bash
make app-bash
```

- Go to application console

```bash
make app-console
```
