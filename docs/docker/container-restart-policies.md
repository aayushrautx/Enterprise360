
# Docker Container Restart Policies

## 1. Overview

Docker restart policies define how Docker handles
containers when they stop or fail.

They help maintain the availability of long-running
services such as Keycloak, PostgreSQL, and Redis.

## 2. Available Restart Policies

### 2.1 no

```yaml
restart: "no"
```

- Never automatically restarts the container.
- This is the default restart policy.

### 2.2 always

```yaml
restart: always
```

- Automatically restarts the container if it stops.
- Restarts it when the Docker daemon restarts.
- A manually stopped container can start again
  when the Docker daemon restarts.

### 2.3 on-failure

```yaml
restart: on-failure
```

- Restarts only when the container exits with
  a non-zero exit code.
- Does not restart after a successful exit.

Maximum retry example:

```yaml
restart: on-failure:5
```

### 2.4 unless-stopped

```yaml
restart: unless-stopped
```

- Automatically restarts the container if it crashes.
- Restarts it when the Docker daemon restarts.
- Does not restart if it was manually stopped,
  even after the Docker daemon restarts.

## 3. Comparison

| Policy | Automatic restart | Daemon restart |
|---|---|---|
| no | No | No |
| always | Yes | Yes |
| on-failure | Only on failure | Depends on existing restart state |
| unless-stopped | Yes | Yes, unless manually stopped |

## 4. Recommended Policy

For long-running infrastructure services,
`unless-stopped` is generally a good default.

Example:

```yaml
services:
  keycloak:
    image: quay.io/keycloak/keycloak:26.8.2
    restart: unless-stopped
```

## 5. Important Notes

- Restart policies are managed by Docker.
- They do not fix application-level errors.
- Docker applies restart policies after a container
  has been successfully running for at least 10 seconds.
