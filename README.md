# takuto.de website code

This repository contains the source code of my home page. It is used for updating & deploying the site.

Released under [MIT](LICENSE).

## Local development (Docker Compose)

You need a recent version of Docker and Docker Compose installed.

To start the development environment:

```shell
docker compose -f docker-compose.yml -f docker-compose.local.yml up --build
```

Open [http://localhost:8080](http://localhost:8080) in your browser.

## Production

The production setup uses `docker-compose.prod.yml` which includes nginx-proxy and acme-companion services. This is deployed via Ansible and not intended for local use.
## The Computer for guests

`computer.takuto.de` proxies to the Computer, the voice assistant on
tijgereend, over the tailnet (`svc:lcars`, granted to `tag:srv-web` in the
tailnet policy). Every visitor is a guest there: the Computer tells owner and
guest apart by the Tailscale tag of the calling device, and Tailscale Serve
replaces `X-Forwarded-For` with this server's address.

The link is `https://computer.takuto.de/<token>`; the token is the GitHub
secret `COMPUTER_GUEST_TOKEN` and the 1Password item "Computer guest link
(computer.takuto.de)". Opening it sets a cookie; without it every request
gets a 404, as the subdomain itself is public in the certificate logs.
At most 4 turns run at once, for all guests together. Sync is not offered:
all guests share this server's identity there, and with it the Computer's
per-device limits.

Turning it off:

- On its own: after `computer_guest_until` in `ansible/group_vars/all.yml`
  (UTC, last day served) every request gets a 404.
- At once: `ssh root@takuto.de docker stop computer-guest` (the next deploy
  starts it again), or remove the `tag:srv-web` grant from the tailnet policy.
- For good: delete the `COMPUTER_GUEST_TOKEN` secret and run the workflow;
  a deploy without the token removes the container. This includes a local
  `ansible-playbook` run without the variable set.

## nginx metrics

`nginx-metrics` (Grafana Alloy) counts nginx-proxy's access log lines from
journald and serves the counts on port 9113, for Prometheus on homelab over
the tailnet: requests, bytes and response time per site and status. The log
itself goes nowhere. The log format is set on nginx-proxy (`LOG_FORMAT` in
`docker-compose.prod.yml`) and parsed in `nginx-metrics/config.alloy`;
change both together.
