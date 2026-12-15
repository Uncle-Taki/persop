# Run Perso locally with your Telegram account

This runs the web app on your computer and authorizes its Telegram gateway as a client of your existing account. Open Perso in your browser; it is not installed inside Telegram and does not use a BotFather bot token.

## 1. Prepare an isolated local instance

Install Docker Engine with Compose v2.24+ and Python 3. Docker must be running and your user must be able to run it. Network access is needed for image downloads, builds, and Telegram.

Use the existing checkout, including its current local changes:

```sh
cd /home/mehdi/Project/leela/persop
rtk docker compose version
rtk git submodule status
```

If submodules are absent, initialize them with `rtk git submodule update --init --recursive`. For a separate clean checkout instead, clone with `rtk git clone --recurse-submodules https://github.com/Uncle-Taki/persop.git perso-local` and work from that directory; a clone will not include uncommitted changes in this checkout.

All commands below use the Compose project `perso-local` and a new `.env.local`. This gives the local instance separate database and Telegram session volumes from the default `perso` deployment. Keep using the same project name and environment file on subsequent runs.

```sh
rtk python3 scripts/setup-env.py --output .env.local
rtk chmod 600 .env.local
rtk git check-ignore .env.local
```

The generator refuses to overwrite an existing file. If `.env.local` already exists, inspect it privately and reuse it only if it belongs to this instance. If `git check-ignore` does not report the file, add `.env.local` to your local Git exclude file before staging changes. Never commit credentials.

## 2. Configure your account

Obtain your own `api_id` and `api_hash` from [my.telegram.org](https://my.telegram.org), under **API development tools**. See [Telegram's official instructions](https://core.telegram.org/api/obtaining_api_id).

Open `.env.local` in your editor. Change these entries, retaining all other generated secrets:

```dotenv
ENVIRONMENT=development
AUTH_COOKIE_SECURE=false
TELEGRAM_APP_ID=YOUR_NUMERIC_API_ID
TELEGRAM_APP_HASH=YOUR_API_HASH
TELEGRAM_PHONE_NUMBER=+989123456789
TELEGRAM_MOCK_MODE=false
LLM_ENABLED=false
OUTREACH_ENABLED=false
FRONTEND_PORT=3001
```

Replace the sample phone with yours in international format. `development` and the non-Secure cookie setting are required for this local HTTP workflow. The frontend binds only to `127.0.0.1`; open it at `http://localhost:3001`. Do not use these HTTP settings for a public deployment.

Keep `TELEGRAM_SESSION_STORAGE_KEY` unchanged for the lifetime of this instance: it decrypts the saved session. Your browser username/password are the generated `BOOTSTRAP_ADMIN_USERNAME` and `BOOTSTRAP_ADMIN_PASSWORD`; these are separate from Telegram credentials. Enter Telegram codes and 2FA passwords only at the interactive login prompt below.

The existing `scripts/preflight.py` checks production HTTPS settings, so it will reject this local development configuration. Do not use its result as a local startup gate.

## 3. Build and start the app

```sh
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml config --quiet
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml up -d --build postgres mongodb redis migrate backend-api frontend
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml ps -a
```

Compose also starts required dependencies, including the local LLM mock service; `LLM_ENABLED=false` keeps LLM processing disabled. Wait for the API and database services to become healthy. The migration container should exit successfully with code 0.

Open `http://localhost:3001` and sign in with the bootstrap account from `.env.local`. Use the normal URL without `?mode=demo`.

## Telegram-only local SOCKS proxy

For this Linux local setup, the desktop SOCKS5 proxy listens on `127.0.0.1:10808`. A container cannot reach the host's loopback directly. Use the optional relay; it shares a private Unix socket with the gateway and forwards bytes to that host-loopback port. It publishes no TCP port and requires no changes to the desktop proxy's LAN access.

In `.env.local`:

```dotenv
COMPOSE_PROFILES=local-telegram-proxy
TELEGRAM_PROXY_URL=socks5+unix:///data/proxy/socks.sock
LLM_DNS_SERVER=192.168.1.1
LLM_FORCE_IPV4=true
```

Start the relay and gateway after building the current backend:

```bash
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml --profile local-telegram-proxy up -d --build --no-deps telegram-proxy-relay telegram-gateway
```

The relay uses host networking to reach `127.0.0.1:10808`; its socket volume is mounted only in the relay and Telegram gateway. The proxy application must be running. The same Telegram-only proxy applies to normal gateway operation, phone-code login and QR login. Stop the gateway before interactive login, leaving the relay running. A failed configured proxy does not fall back to direct Telegram connections.

For a SOCKS proxy already reachable from the container, a standard `socks5://HOST:PORT` or `socks5h://HOST:PORT` URL can be used instead; the relay is then unnecessary. Clearing `TELEGRAM_PROXY_URL` restores direct Telegram dialing.

LLM provider HTTP clients always bypass environment HTTP proxies. Their own DNS and IPv4 settings are independent of Telegram; no global Docker or host DNS settings are changed. See [LOCAL_LLM_SETUP.md](LOCAL_LLM_SETUP.md).

Keeping `COMPOSE_PROFILES=local-telegram-proxy` in `.env.local` enables the relay dependency on normal gateway starts. When restarting after `down`, the explicit `--profile local-telegram-proxy` flag is also available. Keep the same project name so the shared socket volume and Telegram session volume remain consistent.

## 4. Authorize your Telegram account

Stop the gateway before interactive authorization, including when repeating login or switching accounts. The gateway holds an exclusive file lock (`perso_session.dat.lock`); attempting interactive authorization while the gateway runs will fail with a lock error.

### Option A: QR code login (Recommended)

Use QR code login if sign-in codes sent to your Telegram app or SMS do not arrive, or to link desktop devices directly:

1. Stop the running gateway:
   ```sh
   rtk docker compose -p perso-local --env-file .env.local -f compose.yaml stop telegram-gateway
   ```

2. Build the updated gateway image containing the QR login command:
   ```sh
   rtk docker compose -p perso-local --env-file .env.local -f compose.yaml build telegram-gateway
   ```

3. Run the interactive QR login command:
   ```sh
   rtk proxy docker compose -p perso-local --env-file .env.local -f compose.yaml run --rm --no-deps -it telegram-gateway login-qr
   ```

4. Scan the rendered QR code:
   In the official Telegram app on your phone or desktop:
   **Settings → Devices → Link Desktop Device**
   Point your camera at the scannable terminal QR code.

   - **Already authorized:** If an existing session for this account is already active, the command prints `Existing Telegram session is already authorized.` and exits successfully without generating a new login token.
   - **Token expiration:** Telegram QR tokens expire every ~30 seconds. The command automatically requests a renewed token and updates the terminal display (`--- QR code refreshed (previous token expired) ---`) without overlapping requests, busy polling, or code requests.
   - **Two-Step Verification (2FA):** If 2FA is active on your Telegram account, the command prompts `Telegram 2FA password: ` with hidden terminal input. Enter your password to complete authorization.
   - **Account verification & safe mismatch handling:** When `TELEGRAM_PHONE_NUMBER` is configured in `.env.local`, the command normalizes digits and verifies that the authorized account matches. If a different account scans the code, authorization is rejected, and the session file is rolled back (restoring any prior session or removing the mismatched session) so the gateway cannot silently ingest messages under the wrong account. Unrelated sessions in the directory are never deleted, and no account-wide logout is executed.

### Option B: Phone-code login

If you prefer signing in with an SMS or in-app code:

```sh
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml stop telegram-gateway
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml run --rm -it telegram-gateway login
```

Enter the Telegram sign-in code and, if requested, your Telegram two-step verification password in the terminal.

### Starting services after login

After authorization succeeds via either method:

```sh
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml up -d telegram-gateway message-worker
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml logs --tail=100 telegram-gateway message-worker
```

The gateway owns the single connected encrypted session stored in `/data/sessions/perso_session.dat`.
- Preserve `TELEGRAM_SESSION_STORAGE_KEY` in `.env.local` for the lifetime of this instance, as it decrypts this session.
- Do not copy a running deployment's session volume into this instance or run two gateways against the same session file.
- Your official Telegram app can remain in normal use on your phone or desktop.

## 5. Configure and verify ingestion

With `ENVIRONMENT=development`, your own messages in monitored groups and channels are collected for local testing. Other environments still ignore outgoing messages. Outgoing private messages are always ignored to avoid treating sent messages as seller replies. A product name alone may not create an offer: use clear seller text such as `فروش کپسول ویاس` in a test group. Buyer matches also require a source assignment.

1. In Perso, configure your profile and interests using the live catalog.
2. Register one Telegram source your account can access, using its username or supported link. Join private groups/channels in the official Telegram app first if necessary.
3. If using a separate buyer account, grant that buyer access to the source through the administrator controls.
4. Confirm source resolution succeeds and review gateway/worker logs for authorization or processing errors.
5. Check that relevant source messages produce persisted offers and matches. Not every message is an offer or matches an interest; an empty marketplace alone does not prove ingestion failed.

Initial history is limited to 100 messages per source by default. To deliberately increase it, add `TELEGRAM_BACKFILL_LIMIT=500` to `.env.local` (maximum 1000) and recreate the gateway with the `up -d telegram-gateway` command above.

Deterministic processing works with LLM processing disabled. Outbound outreach stays disabled in this workflow.

## 6. Everyday operation

Restart the configured stack after stopping it:

```sh
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml up -d postgres mongodb redis migrate backend-api frontend telegram-gateway message-worker
```

Stop it while preserving all data and the saved Telegram login:

```sh
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml down
```

Do not add `-v`: that deletes the instance's named volumes. Preserve `.env.local` securely along with backups, especially the Telegram session key. See the parent README's backup workflow, substituting `--project perso-local --env-file .env.local`.

## Troubleshooting

- **Browser login fails:** verify `ENVIRONMENT=development` and `AUTH_COOKIE_SECURE=false`, then recreate `backend-api` using `up -d backend-api`. Read API logs if it still fails. Bootstrap credentials do not reset an already initialized account's password.
- **Port in use:** change `FRONTEND_PORT` and recreate `frontend` using `up -d frontend`.
- **Session locked:** stop this instance's gateway before running `login`; check for another login container. Do not remove a lock to bypass a live session owner.
- **No Telegram connection:** check credentials privately, confirm login completed, and verify the Docker containers can reach Telegram. A host browser's connectivity does not prove container connectivity.
- **Startup fails:** inspect `logs --tail=100 migrate backend-api postgres mongodb redis` using the same Compose prefix. Avoid sharing logs containing private source data or secrets.

This document describes the checked-in configuration. Writing it does not start containers or authorize a Telegram session; complete the interactive steps yourself.
