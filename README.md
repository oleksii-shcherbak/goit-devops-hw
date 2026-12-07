# goit-devops-hw
Homework for the GoIT Neoversity DevOps CI/CD course

## Install development tools on Ubuntu or Debian

`install_dev_tools.sh` installs Docker, Docker Compose, Python 3.9 or newer,
and Django through pip. It skips tools that are already installed.

Run the script from the repository root as your regular user:

```bash
./install_dev_tools.sh
```

The script calls `sudo` when it needs to install system packages. Running the
whole script with `sudo` can put the Django environment in root's home
directory.

## Use Django

If the script created a virtual environment, activate it with:

```bash
source "${XDG_DATA_HOME:-$HOME/.local/share}/dev-tools/venv/bin/activate"
python -m django --version
```

If Django was already installed for the selected Python interpreter, the script
reports that and skips creating the environment.

## Optional Docker setup

To run Docker without `sudo`, add your user to the `docker` group:

```bash
sudo usermod -aG docker "$USER"
```

Sign out and back in for the change to take effect. Membership in the
`docker` group grants root-equivalent access.
