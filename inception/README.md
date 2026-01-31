*This project has been created as part of the 42 curriculum by <login>.*

# Inception (Docker)

## Description
Small infrastructure built with Docker Compose on a virtual machine:
- NGINX (TLSv1.2/TLSv1.3 only) as the single entrypoint on port 443
- WordPress running on PHP-FPM (no NGINX inside)
- MariaDB (no NGINX inside)
- One Docker network
- Two persistent volumes:
  - MariaDB data
  - WordPress files

Debian host VM can be minimal (no GUI). The stack itself runs inside Docker.

## Instructions
1) Edit `srcs/.env` with your 42 login and desired non-secret settings.
2) Run:
   - `make`
3) Add (on your host / on your workstation):
   - `your_vm_ip  <login>.42.fr` to your `/etc/hosts`

To stop:
- `make down`

To clean containers:
- `make clean`

To remove everything including data:
- `make fclean`

## Resources
- Docker documentation (Dockerfiles, Compose, volumes, networks, secrets)
- NGINX documentation (TLS configuration, FastCGI)
- WordPress documentation (recommended PHP extensions, wp-config)
- MariaDB documentation (initialization and privileges)

### AI usage
AI was used to scaffold the project structure and draft configuration templates.
All scripts and configs must be reviewed, understood, and tested by the student.

## Design choices and comparisons
- Virtual Machines vs Docker:
  VM isolates the whole OS; containers isolate processes using the host kernel.
- Secrets vs Environment Variables:
  `.env` is for non-confidential settings; secrets are mounted as files at runtime.
- Docker Network vs Host Network:
  A user-defined bridge network provides container DNS and isolation (host mode is forbidden).
- Docker Volumes vs Bind Mounts:
  Named volumes with bind driver options persist data under `/home/<login>/data` on the host.
