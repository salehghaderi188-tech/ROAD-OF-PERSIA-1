# FreeLLMAPI for ROAD OF PERSIA

FreeLLMAPI is an optional, separate AI API gateway for developer tools. It is **not** a Godot plugin, game runtime dependency, or build requirement. The game must continue to run when FreeLLMAPI is stopped or unavailable.

## Official project

- Repository: https://github.com/tashfeenahmed/freellmapi
- Website: https://freellmapi.co
- Android/Termux guide: https://github.com/tashfeenahmed/freellmapi/blob/main/docs/en/install/02-android-termux.md
- Install/deploy guide: https://github.com/tashfeenahmed/freellmapi/blob/main/docs/en/install/01-install.md

Use the official upstream repository. Do not copy its source code into this game repository.

## Android installation (experimental)

The upstream project's Android guide describes a Termux installation. It is community-supported/experimental and requires Android 7+, approximately 1 GB free storage, Termux from F-Droid, and Node.js 22.13+.

In Termux:

```sh
pkg update
pkg upgrade -y
pkg install -y nodejs-lts git
node --version
git clone https://github.com/tashfeenahmed/freellmapi.git
cd freellmapi
npm install --no-audit --no-fund
npm run dev
```

Open the local dashboard URL printed by the app. The upstream Android guide currently documents the dashboard at `http://localhost:5173` and API at `http://localhost:3001/v1`.

Add provider credentials only inside the FreeLLMAPI dashboard. Create its unified API key there. Never paste provider keys or the unified key into this repository, source files, screenshots, GitHub Issues, or commits.

## Connect a compatible coding client

For a client that supports OpenAI-compatible endpoints, use:

- Base URL: `http://localhost:3001/v1`
- API key: the unified key generated in the FreeLLMAPI dashboard
- Model: `auto` or a model ID shown by the running router

Exact configuration depends on the coding client. FreeLLMAPI does not automatically connect GitHub, Godot, or ChatGPT merely by being installed.

## Safe use for this project

Use an AI coding client to:
1. Read project files and explain Godot errors.
2. Propose small, reviewable GDScript changes.
3. Check scene/resource paths and project settings.
4. Draft tests and documentation.
5. Explain import warnings for GLB assets.

Require human review before applying changes. Run the Godot validation workflow after changes. Do not let an agent delete assets, rewrite project settings, or push directly to the default branch without review.

## Security and reliability

- Keep FreeLLMAPI local to the device whenever possible.
- Do not expose its dashboard or API to the public internet.
- Do not use `HOST=0.0.0.0` or LAN exposure unless the network is trusted and access is protected.
- Keep API keys out of Git; rotate any key accidentally committed.
- Free provider tiers can have changing quotas, latency, availability, and terms. This is a development aid, not a production dependency.
- The game must not make AI API calls during normal gameplay.

## Status

This document records the integration plan only. It does not install FreeLLMAPI on the phone, create provider accounts, generate API keys, or configure a third-party coding client.
