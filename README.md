# DevOps Capstone Template

![Build Status](https://github.com/NL66278/devops-capstone-project/actions/workflows/ci-build.yaml/badge.svg)

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![Python 3.9-3.13](https://img.shields.io/badge/Python-3.9--3.13-green.svg)](https://shields.io/)

This repository contains the starter code for the project in [**IBM-CD0285EN-SkillsNetwork DevOps Capstone Project**](https://www.coursera.org/learn/devops-capstone-project?specialization=devops-and-software-engineering) which is part of the [**IBM DevOps and Software Engineering Professional Certificate**](https://www.coursera.org/professional-certificates/devops-and-software-engineering)

## Usage

You should use this template to start your DevOps Capstone project. It contains all of the code that you will need to get started.

Do Not fork this code! It is meant to be used by pressing the  <span style=color:white;background:green>**Use this Template**</span> button in GitHub. This will copy the code to your own repository with no connection back to the original repository like a fork would. This is what you want.

## Development Environment

These labs were designed to be executed in the IBM Developer Skills Network Cloud IDE with OpenShift, but this copy has been adapted to run locally on a laptop with **Python 3.13** (or the system `python3`, e.g. 3.10 in the course environment) and **Docker**.

### Prerequisites

- Python: `python3.13` if available, otherwise the system `python3` (3.9–3.13). On Debian/Ubuntu locally: `sudo apt-get install -y python3.13 python3.13-venv`
- Docker

### Setup

Initialize the environment with `bin/setup.sh` by sourcing it. (*Note: DO NOT run this program as a bash script. It sets environment variables and so must be sourced*):

```bash
source bin/setup.sh
```

This uses Python 3.13 when available and otherwise the system `python3` (it prints the version it found, e.g. 3.10 in the course environment), creates a Python virtual environment at `~/venv` and activates it, installs the dependencies from `requirements.txt`, and creates a `.env` file from `.env.example`.

After sourcing it your prompt should look like this:

```bash
(venv) openeyedev@laptop:~/devops-capstone-project$
```

The database connection is configured through the `DATABASE_URI` environment variable in the `.env` file (gitignored; see `.env.example`). The Makefile loads `.env` for every target and the Flask CLI loads it automatically, so no manual exports are needed.

## Useful commands

Under normal circumstances you should not have to run these commands. They are performed automatically at setup but may be useful when things go wrong:

### Activate the virtual environment

You can activate the Python environment (3.13, or the system `python3` version, whichever was used during setup) with:

```bash
source ~/venv/bin/activate
```

### Installing Python dependencies

These dependencies are installed as part of the setup process but should you need to install them again, first make sure that the virtual environment is activated and then use the `make install` command:

```bash
make install
```

### Running the tests

```bash
make tests
```

### Starting the service

```bash
make run
```

then browse to <http://localhost:8000> (or use `http http://localhost:8000/health`). Alternatively use the Flask CLI: `flask run`.

### Starting the Postgres Docker container

The labs use Postgres running in a Docker container. Start it with:

```bash
make db
```

This starts Postgres in a Docker container published on host port **5433** (not the default 5432) so it does not clash with any other Postgres instance on your machine. The matching `DATABASE_URI` is `postgresql://postgres:postgres@localhost:5433/postgres` in `.env`. The image is `postgres:18-alpine` when available, otherwise the original `postgres:alpine`. You can use the `docker ps` command to make sure that postgres is up and running.

The container is named `postgresql` when that name is free (e.g. in the course environment), so the course lab command `docker run --link postgresql -p 8080:8080 -e DATABASE_URI=postgresql://postgres:postgres@postgresql:5432/postgres accounts` works — the `--link` only needs the container *name*, the app reaches it on the internal port 5432. When the name `postgresql` is already taken (your laptop, where an existing container sits on port 5432), `make db` uses the name `devops-capstone-postgres` on port 5433 instead and also starts the existing `postgresql` container. Always run `make db` before that lab command: `--link postgresql` fails with "No such container: postgresql" if the container does not exist yet.

## Project layout

The code for the microservice is contained in the `service` package. All of the test are in the `tests` folder. The code follows the **Model-View-Controller** pattern with all of the database code and business logic in the model (`models.py`), and all of the RESTful routing on the controller (`routes.py`).

```text
├── service         <- microservice package
│   ├── common/     <- common log and error handlers
│   ├── config.py   <- Flask configuration object
│   ├── models.py   <- code for the persistent model
│   └── routes.py   <- code for the REST API routes
├── setup.cfg       <- tools setup config
└── tests                       <- folder for all of the tests
    ├── factories.py            <- test factories
    ├── test_cli_commands.py    <- CLI tests
    ├── test_models.py          <- model unit tests
    └── test_routes.py          <- route unit tests
```

## Data Model

The Account model contains the following fields:

| Name | Type | Optional |
|------|------|----------|
| id | Integer| False |
| name | String(64) | False |
| email | String(64) | False |
| address | String(256) | False |
| phone_number | String(32) | True |
| date_joined | Date | False |

## Your Task

Complete this microservice by implementing REST API's for `READ`, `UPDATE`, `DELETE`, and `LIST` while maintaining **95%** code coverage. In true **Test Driven Development** fashion, first write tests for the code you "wish you had", and then write the code to make them pass.

## Local Kubernetes Development

This repo can also be used for local Kubernetes development. It is not advised that you run these commands in the Cloud IDE environment. The purpose of these commands are to simulate the Cloud IDE environment locally on your computer. 

At a minimum, you will need [Docker Desktop](https://www.docker.com/products/docker-desktop) installed on your computer. For the full development environment, you will also need [Visual Studio Code](https://code.visualstudio.com) with the [Remote Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) extension from the Visual Studio Marketplace. All of these can be installed manually by clicking on the links above or you can use a package manager like **Homebrew** on Mac of **Chocolatey** on Windows.

Please only use these commands for working stand-alone on your own computer with the VSCode Remote Container environment provided.

1. Bring up a local K3D Kubernetes cluster

    ```bash
    $ make cluster
    ```

2. Install Tekton

    ```bash
    $ make tekton
    ```

3. Install the ClusterTasks that the Cloud IDE has

    ```bash
    $ make clustertasks
    ```

You can now perform Tekton development locally, just like in the Cloud IDE lab environment.

## Author

[John Rofrano](https://www.coursera.org/instructor/johnrofrano), Senior Technical Staff Member, DevOps Champion, @ IBM Research, and Instructor @ Coursera

## License

Licensed under the Apache License. See [LICENSE](LICENSE)

## <h3 align="center"> © IBM Corporation 2022. All rights reserved. <h3/>
