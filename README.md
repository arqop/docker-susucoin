# Susucoin daemon image

[![Image build](https://github.com/arqop/docker-susucoin/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-susucoin/actions/workflows/publish.yml)

Independent image repository for the upstream Susucoin daemon. Source fork: https://github.com/arqop/susucoin. Pinned commit: af7616171f814313f8bdea43a3186ffaec9770f8. Codeload archive SHA-256: 3173ba18a52eeec007182efc84b64010c33f055213fca6227cda653e006c2410. Runtime version: 0.16.99.2. amd64 build uses a pinned Ubuntu 18.04 image and keeps the compatibility fixes from Elias.

The daemon runs directly as UID/GID 10001 with a real /home/susucoin. Mount persistent data with susucoin.conf at /home/susucoin/.susucoin. The Compose example publishes default P2P TCP 8877 only; RPC TCP 8876 remains private.

Use unique RPC credentials in the mounted config and restrict RPC access to required clients. The image does not generate credentials and does not contain chain data. GitHub Actions publishes versioned tags.

Docker materials use MIT; licenses/upstream-COPYING retains the upstream license.
