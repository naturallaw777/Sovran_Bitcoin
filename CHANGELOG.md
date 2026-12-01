# Changelog

All notable changes to Sovran_Bitcoin are documented here.

This project follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.2.2] - 2026-12-01

### Changed

- Updated the vendored Ride The Lightning (`rtl`) package from `0.15.17` to
  `0.15.18` (upstream release `v0.15.18` / `0.15.18-beta`, 2026-11-30),
  refreshing the source and production `node_modules` hashes and aligning the
  evaluation-time Node.js 22 floor with upstream (`nodejs_22 >= 22.23.5`,
  already provided by the locked `nixpkgs`):
  - Adds LND invoice cancellation from the UI (`Actions` menu and invoice
    dialog), displays routing/forwarding/rebalance fees in sats instead of
    msats, sends a 2,500-address recovery window on LND seed restore, fixes
    daylight-saving monthly report booking, and enables 2FA setup over plain
    HTTP (including Tor `.onion` addresses).
  - Binds session tokens to their session (invalidated on logout, inactivity,
    or password change; max 1-day lifetime), authenticates WebSockets on the
    first message instead of subprotocols with automatic reconnect backoff, and
    strips authentication headers and channel backup payloads from logs.
    Extended `tests/rtl.nix` to assert token invalidation after logout.
- Refreshed the locked `nixpkgs` `nixos-unstable` revision from `2786a2a`
  (2026-11-21) to `e713fda` (2026-11-29), updating Nixpkgs-provided stack and
  system components:
  - `nbxplorer`: `2.6.17` → `2.6.23` (fixes Bitcoin Core v30+ `GetUnused` on
    wallets with legacy RPC imports, PostgreSQL startup retries, and an indexer
    handshake hang after an exception, and refreshes .NET / NBitcoin
    dependencies).
  - `nginx` (used by `mempool-frontend`): `1.30.7` → `1.30.8` (fixes
    `CVE-2026-132779`, excessive CPU usage when using `ssl_early_data`; NixOS
    `services.nginx` logrotate also hardens its `USR1` signal check).
  - `systemd`: `262` → `262.2`.
  - Unchanged stack & runtime versions: `bitcoin` `32.1`, `lnd` `0.21.8-beta`,
    `lndinit` `0.1.38-beta`, `lndconnect` `0.2.1`, `electrs` `0.12.1`,
    `btcpayserver` `2.4.7`, `tor` `0.4.9.17`, `nodejs_22` `22.23.5`,
    `nodejs_26` `26.13.1`, `python3` `3.14.10`, `openssl` `3.5.9` (vendored
    `mempool` remains `3.3.2`).
- Bumped the vendored `sovran-nwc` package from `2.2.2` to `2.2.3`, shipping
  the audit-log rotation policy (`sovran-nwc-audit.logrotate`); `GET /api/info`
  now reports `sovran-nwc-2.2.3`.
- Removed the temporary `electrs` `pkg-config` / `zstd` build-input override in
  `flake.nix` now that `NixOS/nixpkgs#585046` has reached `nixos-unstable`.

### Security

- Ride The Lightning `0.15.18` invalidates bearer session tokens when their
  backing session ends (logout, inactivity timeout, or password change), caps
  session lifetime to one day, requires matching session cookies alongside
  tokens, authenticates WebSockets via first message rather than URL/subprotocol
  headers, masks authentication headers in debug logs, and refuses weak
  placeholder passwords (`password`, `changeme`, `moneyprintergobrrr`) until
  changed.
- Configured automatic weekly `logrotate` rotation for the Sovran NWC audit log
  (`/var/log/sovran-nwc-audit.log`, 12-week retention, compressed, truncated
  in-place so open file descriptors under `ProtectSystem=strict` stay valid)
  whenever `services.albyhub.enable = true`.
- Removed three unused DoS- and probing-risk RPC methods (`scantxoutset`,
  `verifytxoutproof`, `getblockfrompeer`) from the public `bitcoind` RPC
  whitelist (`modules/bitcoind-rpc-public-whitelist.nix`), and updated
  `tests/bitcoin-btcpay-hardening.nix` accordingly.

### Documentation

- Revised `SECURITY.md` for clarity, consistency, and automatic audit-log
  rotation details.
- Enhanced `README.md` with upstream project links, the updated RTL Node.js
  `22.23.5` floor, and clearer descriptions of Sovran NWC and the flake's
  package/overlay outputs.

### Upgrade notes

- Refresh the flake input on the host and rebuild:

  ```bash
  nix flake update sovran-bitcoin
  sudo nixos-rebuild switch --flake .#myhost
  ```

- **RTL `0.15.18`:** Reload any open RTL browser tabs after upgrading so they
  pick up the new first-message WebSocket authentication and `POST` node
  selection. Note that 2FA setup now works over plain HTTP (including Tor
  `.onion` hidden services). If you import `overlays.default` against your own
  host `nixpkgs`, ensure it provides `nodejs_22 >= 22.23.5`.
- No configuration migration is required. Nodes with NWC (`services.albyhub`)
  enabled automatically gain `/etc/logrotate.d/sovran-nwc-audit` and weekly
  log rotation on switch.

## [1.2.1] - 2026-11-21

### Changed

- Refreshed the locked `nixpkgs` `nixos-unstable` revision from `f4a03c0`
  (2026-11-07) to `2786a2a` (2026-11-21). Notable updates include LND
  `0.21.6-beta` → `0.21.8-beta`, electrs `0.12.0` → `0.12.1`, Tor
  `0.4.9.16` → `0.4.9.17`, nginx `1.30.6` → `1.30.7`, Node.js 22
  `22.23.4` → `22.23.5`, and Node.js 26 `26.13.0` → `26.13.1`.
- Added an electrs build-input override for compatibility with nixpkgs
  revisions missing its zstd build dependencies.

### Fixed

- Kept credential-derived data out of the Sovran NWC scoped-credential warning.
- Passed test credentials in memory instead of writing them to a clear-text file.

## [1.2.0] - 2026-11-09

### Changed

- Refreshed the locked `nixpkgs` revision from `31ecbaca` (2026-10-27) to
  `f4a03c0` (2026-11-07), tracking `nixos-unstable`, updating Nixpkgs-provided
  stack and runtime components:
  - `bitcoin` (Bitcoin Core): `31.1` → `32.1` — a major upstream release; see
    Upgrade notes.
  - `lnd`: `0.21.4-beta` → `0.21.6-beta`
  - `btcpayserver`: `2.4.6` → `2.4.7`
  - `tor`: `0.4.9.14` → `0.4.9.16`
  - `nodejs_26` / `nodejs-slim_26` (used by `mempool`): `26.12.1` → `26.13.0`
  - `python3` (used by `sovran-nwc`): `3.14.8` → `3.14.10`
  - Unchanged: `electrs` `0.12.0`, `nbxplorer` `2.6.17`, `lndinit`
    `0.1.38-beta`, `nodejs_22` `22.23.4`, `openssl` `3.5.9`.
- Updated the vendored Ride The Lightning package from `0.15.16` to `0.15.17`
  (upstream release 2026-11-06), refreshing the source and production
  dependency hashes. The local root-redirect patch was dropped now that
  upstream redirects requests into `/rtl/` itself (preserving upstream
  query-string handling), and the RTL regression checks now also verify that
  logout expires the session and both CSRF cookies at `Path=/rtl`.

### Added

- Sovran NWC (`sovran-nwc` 2.2.0): `get_budget` (NWC-13) and `lookup_payment`
  (NWC-09). `get_budget` has its own connection scope, independent of
  `get_balance`, and returns an empty result when no budget is configured;
  budget usage now also respects the configured renewal period (calendar
  windows in UTC, matching enforcement). `lookup_payment` reconciles a single
  payment by `transaction_id`, `payment_hash`, or `invoice` and never reveals
  other wallets' records. Note: `get_budget` answers `RESTRICTED` for
  connections created before this release until the wallet is re-created
  (secret rotation preserves scopes); `lookup_payment` works for existing
  connections immediately.
- Sovran NWC: NIP-42 relay authentication. The daemon now answers relay
  `AUTH` challenges with a kind-22242 event (signed by the oldest wallet key)
  and re-issues its subscription afterwards, so auth-required relays —
  including most self-hosted ones — serve NWC requests. Relays that restrict
  reads to the authenticated pubkey can only serve that one wallet per
  connection.

### Security

- Sovran NWC (`sovran-nwc` 2.1.0): API token scopes are bound to credentials,
  not to the client-requested permission. The internet-facing `nwc-lnurl`
  unit now holds a dedicated invoice-scoped secret
  (`/var/lib/albyhub/lnurl-api-password`, generated automatically on first
  daemon start after upgrade) and can no longer read the daemon unlock
  password; presenting its secret while asking for a `full` token returns
  HTTP 403.
- Sovran NWC (2.1.0): invoice lifecycle. Pending invoices are reconciled in
  batches via LND `ListInvoices`, are canceled on LND and marked `expired`
  once past their BOLT11 expiry, and are canceled after internal
  wallet-to-wallet settlement so they cannot be paid a second time
  externally. A per-wallet pending-invoice cap
  (`NWC_MAX_PENDING_INVOICES`, default 200) protects LND's node-global
  invoice table.
- Sovran NWC (2.0.1 hardening): NIP-47 request freshness/expiry checks and
  per-connection rate limiting, encryption negotiated from event tags,
  unknown-wallet events filtered before signature verification, wallet
  (not node) pubkey in `get_info`, management-API parameter validation,
  audit logging of wallet/invoice/payment events, and a threaded LNURL
  service with last-hop `X-Forwarded-For` rate limiting.

### Fixed

- Sovran NWC (`sovran-nwc` 2.2.2): `get_info.pubkey` is sent in 33-byte
  compressed form. Since 2.0.1 the field carried the wallet's 64-character
  x-only key, but rust-nostr 0.43 — the NWC stack in BitBanana <= 1.1.x —
  types it as `secp256k1::PublicKey`, whose JSON deserializer accepts only a
  33-byte compressed (66 hex) or 65-byte uncompressed key. An x-only key makes
  the *entire* response fail (`Can't deserialize response: response={...}`),
  which the app reports as a connection failure while every other method —
  including the daemon's own replies — is fine. This is why 2.2.1 (method
  advertisement only) did not restore BitBanana. The key still identifies the
  wallet, not the LND node, so the node-identity leak the x-only form was
  introduced to prevent stays closed. Clients that read x-only (Zeus) are
  unaffected: they take the 33-byte form or fall back to the pairing pubkey.
  Added `WireTypeCompatibilityTest` in `tests/test_client_compat.py` pinning
  the field to a compressed key.

- Sovran NWC (`sovran-nwc` 2.2.1): `get_info.methods` and the method list in
  the kind-13194 info event no longer advertise extension methods
  (`lookup_payment` from NWC-09, `get_budget` from NWC-13) by default.
  BitBanana speaks NIP-47 through rust-nostr `nostr-sdk` 0.43, whose `Method`
  enum is closed and has no `serde(other)` fallback, so a single unknown name
  makes the *entire* `get_info` response fail to deserialize and the app
  reports a broken connection — while Zeus, which ignores unknown names,
  kept working. That asymmetry is why 2.2.0 broke only BitBanana. Both
  methods remain fully callable and stay discoverable through the
  `extensions` tag (`09`, `13`), which is what extension-aware clients read.
  Operators whose clients all understand them can restore the advertisement
  with `services.albyhub.advertiseExtensionMethods = true` (or
  `NWC_ADVERTISE_EXTENSION_METHODS=1`). Added `tests/test_client_compat.py`
  (6 tests) pinning the advertisement to names every deployed client knows,
  and asserted the module default in `tests/nwc.nix`.

's file-descriptor ceiling by setting
  `systemd.services.electrs.serviceConfig.LimitNOFILE = 65536` (with
  `lib.mkForce`) in `modules/electrs.nix`. RocksDB (upstream default
  `max_open_files = -1`) keeps one open descriptor per `.sst` file; the
  electrs 0.12 (bindex) mainnet index runs to thousands of them (7,873 at the
  time of writing), while systemd's default soft `NOFILE` limit is 1024.
  Descriptor exhaustion made `blockchain.scripthash.subscribe` fail with
  `Too many open files`, aborting every Sparrow/Electrum wallet load with
  `Failed to subscribe to paths`. Verified by a new assertion in
  `tests/bitcoin-btcpay-hardening.nix` that the evaluated unit sets
  `LimitNOFILE = 65536`. Runtime-only change: no reindex, no version
  migration, and existing installs need no action — it takes effect on the
  next service restart.
- Raised `boot.kernel.sysctl."fs.inotify.max_user_watches"` to `524288` in
  the preset, addressing `Failed to add a watch for
  /run/systemd/ask-password: inotify watch limit reached` on long-running
  nodes. The historical leaker in nix-bitcoin-derived stacks is NBXplorer's
  .NET configuration watcher (hit at roughly eleven days uptime in one
  documented case). Recent `nixos-unstable` already ships `524288` as an
  `mkDefault` in `nixos/modules/config/sysctl.nix`; the preset sets it at
  plain priority so overlay consumers on older host nixpkgs (stock ceiling
  8192) are covered too, without an eval-time conflict against the
  upstream `mkDefault`.

### Upgrade notes

- Refresh the flake input on the host and rebuild:

  ```bash
  nix flake update sovran-bitcoin
  sudo nixos-rebuild switch --flake .#myhost
  ```

- **Bitcoin Core 32.1 is a major-version upgrade** (from 31.1). Back up the
  bitcoind data directory and wallet before switching, and give the node a
  runtime smoke test (sync, wallet, RPC) before relying on it; if you need
  to roll back across a major version, restore from the backup rather than
  assuming downgrade compatibility.
- Sovran NWC 2.1.0 splits the LNURL service onto its own invoice-scoped
  credential: `/var/lib/albyhub/lnurl-api-password` is generated
  automatically on the first daemon start after the upgrade, and no manual
  migration is needed. Bearer tokens are in-memory, so the restart drops
  previously issued ones; managers re-authenticate on their own and pairing
  URIs are unaffected.
- Sovran NWC 2.2.0's `get_budget` answers `RESTRICTED` for wallet
  connections created before this release until the wallet is re-created;
  `lookup_payment`, NIP-42 relay authentication, and the BitBanana
  compatibility fixes in 2.2.1/2.2.2 need no action.
- The electrs `LimitNOFILE` raise and the `fs.inotify.max_user_watches`
  raise take effect on service restart; no operator action is required.

### Documentation

- Dropped the Sparrow `Failed to subscribe to paths` troubleshooting section
  from the README: the `LimitNOFILE` fix above ships in the module and needs
  no operator action, so this changelog entry is the record. When verifying
  the limit by hand, read the *soft* value from `/proc/<pid>/limits`;
  `systemctl show -p LimitNOFILE` reports the hard limit and can look correct
  when the soft limit is the problem.
- Trimmed the README to the operator path (install → connect a wallet →
  operate), moving release detail to this changelog where it belongs.

## [1.1.3] - 2026-10-30

### Changed

- Refreshed the locked `nixpkgs` revision from `02c087f3` (2026-10-20) to
  `31ecbaca` (2026-10-27), tracking `nixos-unstable` (~5,590 upstream commits),
  updating Nixpkgs-provided stack and runtime components:
  - `btcpayserver`: `2.4.5` → `2.4.6`
  - `nodejs_22` / `nodejs-slim_22` (used by `rtl`): `22.23.3` → `22.23.4`
  - `nodejs_26` / `nodejs-slim_26` (used by `mempool`): `26.12.0` → `26.12.1`
  - Unchanged Nixpkgs-provided stack components: `bitcoin` `31.1`, `lnd`
    `0.21.4-beta`, `lndinit` `0.1.38-beta`, `electrs` `0.12.0`, `nbxplorer`
    `2.6.17`, and `tor` `0.4.9.14` (vendored `sovran-nwc` remains `2.0.1`).
- Updated the vendored Ride The Lightning package from `0.15.13` to `0.15.16`
  (upstream's `v0.15.16` release is titled `0.15.16-beta`), refreshing the
  source and production dependency hashes. This includes security and
  dependency fixes, `/rtl`-scoped cookies, multi-node session isolation and LND
  channel-backup fixes introduced in `0.15.14`, and extended `tests/rtl.nix`
  smoke checks covering the Node.js runtime assertion, `/` → `/rtl/` redirect,
  `/rtl`-scoped cookies, CSRF enforcement, login, and logout.
- RTL now requires Node.js `22.23.4` or newer in the 22.x series. The flake's
  pinned `nixpkgs` meets this (`22.23.4`); systems importing the overlay with
  their own `nixpkgs` must update it if the package rejects an older Node
  version. RTL's block explorer URL is no longer editable in its UI; configure
  the `BLOCK_EXPLORER_URL` environment variable (`systemd.services.rtl.environment.BLOCK_EXPLORER_URL`)
  instead when overriding the default.
- Updated vendored Mempool (`mempool-backend`, `mempool-frontend`) from `3.3.1`
  to `3.3.2` and aligned its build/runtime toolchain with upstream's Node.js 26
  bump (`nodejs_26` / `nodejs-slim_26`), allowing `mempool-frontend`'s
  `fetchNodeModules` to run strict `npm ci` without `--legacy-peer-deps`.
  Refreshed `mempool/mining-pool-logos` frontend assets (`53972ebbd` →
  `72a6819f9`, adding light-theme `.light.svg` variants and newer pool logos),
  refreshed context in `0001-allow-disabling-mining-pool-fetching.patch`, and
  set `NODE_OPTIONS="--max-old-space-size=4096"` during the localized Angular
  frontend build so <=4 GiB RAM builders with swap do not hit V8's default
  half-RAM heap cap.

### Security

- Updated the Node.js runtimes for RTL (`22.23.4`) and Mempool (`26.12.1`) to
  the October 2026 security releases, fixing the Brotli decoder out-of-bounds
  write (`CVE-2026-111497`) and distrusting certificates affected by the
  eMudhra intermediate-CA compromise. `packages/rtl/default.nix` asserts
  `nodejs_22 >= 22.23.4` at evaluation time so overlay consumers on an older
  host `nixpkgs` fail closed instead of running on an unpatched runtime.
- Ride The Lightning `0.15.16` scopes `_csrf`, `XSRF-TOKEN`, and `connect.sid`
  cookies to `Path=/rtl` rather than `Path=/`, locks block explorer URL
  configuration to server-side config / `BLOCK_EXPLORER_URL`, isolates
  per-node session state (`0.15.14`), and refreshes npm dependencies to clear
  upstream Dependabot alerts.
- BTCPay Server `2.4.6` hardens restricted API key permission scoping
  (including administrator-owned keys), requires CSRF-protected `POST` requests
  for `/logout`, enforces absolute HTTP/HTTPS redirect URLs on API key
  authorization and invoice creation, tightens custom HTML/CSS sanitization,
  and strengthens input validation across Payjoin, webhooks, subscriptions, and
  public forms.

### Upgrade notes

- Refresh the flake input on the host and rebuild:

  ```bash
  nix flake update sovran-bitcoin
  sudo nixos-rebuild switch --flake .#myhost
  ```

- If you import `overlays.default` (`overlays.sovran-bitcoin`) against your own
  `nixpkgs` input rather than using the flake's locked `nixpkgs`, ensure that
  `nixpkgs` provides `nodejs_22` `>= 22.23.4` (and `nodejs_26` /
  `nodejs-slim_26` if building Mempool); `packages/rtl` rejects older `22.x`
  builds at evaluation time.
- RTL's block explorer URL is now read-only in the UI. To override the default,
  set `systemd.services.rtl.environment.BLOCK_EXPLORER_URL` to an endpoint
  consistent with your Tor policy.
- BTCPay Server `2.4.6` removes the legacy per-invoice `notificationEmail`
  field; configure merchant email rules on the store instead if you previously
  relied on per-invoice notification emails.

## [1.1.2] - 2026-10-21

### Changed

- Refreshed the locked `nixpkgs` revision from `55bfb4d7` (2026-10-14) to
  `02c087f3` (2026-10-20), still tracking `nixos-unstable`. The refresh carries
  ~5,600 upstream commits, but every Nixpkgs-provided component of the stack
  resolves to the same version as in `1.1.1`:
  - `bitcoin`: `31.1`, `lnd`: `0.21.4-beta`, `lndinit`: `0.1.38-beta`,
    `electrs`: `0.12.0`, `btcpayserver`: `2.4.5`, `nbxplorer`: `2.6.17`,
    `tor`: `0.4.9.14` (unchanged; verified by diffing the package derivations
    at both revisions).
  - No Sovran module option, service default, or vendored package source
    changed in this release. The refresh updates only transitive/propagated
    inputs, so a rebuild is expected but no configuration migration is.
- Bumped the vendored `sovran-nwc` package from `2.0.0` to `2.0.1`, reflecting
  the payment-path fixes and the TLS context change below. The daemon now
  reports `sovran-nwc-2.0.1` from `GET /api/info`.
- Rewrote `README.md` in a tighter form and reordered the setup sections
  (quick start, node access, NWC wallets); content and options are unchanged.

### Fixed

- Fixed NWC spending failing with `Error Not Found` (HTTP 404) on LND 0.21+.
  LND 0.21 removed the deprecated payment RPCs and their REST routes —
  including `POST /v1/channels/transactions` (`lnrpc.SendPaymentSync`) — as
  announced in the 0.20 release notes ([lnd#10814](https://github.com/lightningnetwork/lnd/pull/10814)),
  so every `pay_invoice` request from a connected NWC client (Zeus, BitBanana,
  Alby, …) reached a REST route that no longer exists and died with LND's 404
  "Not Found" while `get_info`/`get_balance` kept working. `nwc_lnd.pay_invoice`
  now sends payments through `POST /v2/router/send` (`routerrpc.SendPaymentV2`),
  the supported endpoint since LND 0.11:
  - Sends `fee_limit_msat`/`amt_msat` as `SendPaymentRequest` fields
    (the old `fee_limit.fixed_msat` belongs to the removed `SendRequest`).
  - Streams only the terminal `lnrpc.Payment` update
    (`no_inflight_updates`), parsing the newline-delimited JSON body.
  - Reads `payment_preimage`/`payment_hash` as hex strings (the removed
    endpoint returned base64 bytes) and reports `fee_msat` as fees paid.
  - Maps `PaymentFailureReason` to readable NIP-47 `PAYMENT_FAILED` messages
    (e.g. "No route found to destination").
  - The `albyhub.macaroon` permissions (`offchain:read/write`) already cover
    `routerrpc.Router/SendPaymentV2`; no macaroon changes are needed.
- Added `tests/test_lnd_rest_pay.py` covering the `POST /v2/router/send`
  request shape, streaming-response parsing, hex preimage handling, failure
  reason mapping, and the removed-endpoint 404 regression.

- Fixed internal wallet-to-wallet payments returning a fabricated preimage
  (`sha256(payment_hash)`), which fails client-side verification (Zeus
  checks `sha256(preimage) == payment_hash` and rejects such payments).
  LND generates an invoice's preimage at creation (`lnrpc.LookupInvoice`
  returns `r_preimage` even while the invoice is OPEN), so the real
  preimage is now recorded when `make_invoice` runs and resolved from LND
  when a ledger row predates preimage storage. Both ledger rows carry it
  and `payment_sent`/`payment_received` notifications include it.
- Enabled `pay_keysend` (NWC-04) for spend-capable wallets (previously
  `RESTRICTED` even with the spend scope, breaking BitBanana's keysend
  button): spontaneous payments through `POST /v2/router/send` (`dest` =
  the 33-byte pubkey, `amt_msat`, keysend preimage in custom TLV
  `5482373484`, optional extra `tlv_records`). The `pay_invoice` spend
  scope now covers `pay_keysend`, so existing connections gain it without
  re-pairing; receive-only wallets stay `RESTRICTED`, and every keysend is
  still capped by wallet balance and monthly budget.
- Removed the deprecated `multi_pay_invoice`/`multi_pay_keysend` commands
  from the advertised methods (they were advertised via `get_info` but
  answered `NOT_IMPLEMENTED` — clients trusted the advertisement and then
  failed). They were dropped from NIP-47 and only exist as an Alby Hub
  legacy dialect; they now answer `NOT_IMPLEMENTED` explicitly and are no
  longer listed in `get_info`. Batch-payout tools that require them will
  fail fast instead of half-working. Unknown methods in general (e.g.
  `sign_message`) now answer `NOT_IMPLEMENTED` rather than `RESTRICTED`,
  distinguishing "not supported" from "this wallet may not use it".
- Added `tests/test_followups.py` (internal preimage verification incl.
  legacy ledger rows, `multi_pay_*`/unknown-method rejection,
  keysend success/restriction/budget, `get_info` advertisement) and
  keysend request-shape tests in `tests/test_lnd_rest_pay.py`. The NWC test
  suite is now 45 tests.

- Allow loopback IP traffic for `albyhub.service` while retaining nix-bitcoin's deny-by-default network hardening. The NWC daemon needs localhost access for its management API, LND REST, and Tor SOCKS proxy; without the allowlist, the service listened on `127.0.0.1:18080` but local clients timed out.
- Force clearnet NWC relay URLs through the configured Tor SOCKS proxy when Tor is enabled. The daemon's default `wss://relay.getalby.com` endpoints were otherwise dialed directly and blocked by `IPAddressDeny=any`, so pairing URIs were generated but the wallet service never received client requests.
- Fixed `nix flake check` failing to evaluate the `bitcoin-btcpay-hardening`
  check with `error: string '$confFile)' doesn't represent an absolute path`
  (`tests/bitcoin-btcpay-hardening.nix`). The check extracted the generated
  `bitcoin.conf` path with a greedy `builtins.match ".*cat ([^ ]+).*"` against
  `services.bitcoind.preStart`; since `modules/bitcoind.nix` also contains the
  `$(cat $confFile)` config-reinstall guard, the greedy match picked the *last*
  `cat` and returned the shell variable `$confFile)`, which `builtins.readFile`
  rejects. The extraction now anchors on the `/nix/store/` path that
  `cat ${configFile}` actually emits, and throws a readable error if it is ever
  absent. Test-harness only — no service, option or runtime change. This check
  had never evaluated, so no prior release exercised it.

### Security

- Cleared GitHub code scanning alert `py/insecure-protocol` (CWE-327) on
  `ssl.create_default_context()` in `packages/sovran-nwc/nwc_nostr.py`. Python's
  default context already floors at TLS 1.2, but the floor was implicit; both
  outbound TLS contexts (`wss://` NWC relays and the LND REST client) now set
  `minimum_version = ssl.TLSVersion.TLSv1_2` explicitly. Behaviour is unchanged
  on Python 3.10+ — this pins the guarantee in code instead of leaving it to the
  interpreter default, and makes the posture legible to static analysis.
  Certificate and hostname verification were already on (`PROTOCOL_TLS_CLIENT`,
  `CERT_REQUIRED`) and remain on. Added `tests/test_tls_posture.py` (4 tests) so
  a future edit cannot silently drop the protocol floor.

### Upgrade notes

- No configuration migration is required. Refresh the flake input on the host
  and rebuild:

  ```bash
  nix flake update sovran-bitcoin
  sudo nixos-rebuild switch --flake .#myhost
  ```

- The `nixpkgs` refresh triggers a rebuild of the stack, but resolves to the
  same package versions as `1.1.1`; if you pin `services.btcpayserver.package`
  or `services.nbxplorer.package` explicitly, those pins still win.
- Existing NWC pairings keep working: the `pay_invoice` spend scope now also
  covers `pay_keysend`, so clients such as BitBanana gain keysend without
  re-pairing, and no SQLite migration runs. Receive-only wallets stay
  `RESTRICTED` for spending, and every keysend is still capped by wallet
  balance and the monthly budget.

## [1.1.1] - 2026-10-18

### Changed

- Refreshed the locked `nixpkgs` revision from `c59305ba` to `55bfb4d7`
  (`nixos-unstable`), updating Nixpkgs-provided stack components:
  - `lnd`: `0.21.3-beta` → `0.21.4-beta`
  - `lndinit`: `0.1.22-beta` → `0.1.38-beta`
  - `electrs`: `0.11.0` → `0.12.0`
  - `btcpayserver`: `2.4.2` → `2.4.5`
  - `nbxplorer`: `2.6.10` → `2.6.17`
  - `tor`: `0.4.9.13` → `0.4.9.14`
- Updated the vendored Ride The Lightning (`rtl`) package from `0.15.12` to
  `0.15.13` and dropped the removed `boltzMacaroonPath` / `boltzServerUrl`
  fields from the generated `RTL-Config.json`.
- Replaced the external Go Alby Hub fork (`packages/albyhub`) with a Nix-native,
  pure-stdlib Python NWC wallet daemon (`nwc-daemon` in `packages/sovran-nwc`
  `2.0.0`):
  - Implements NIP-47 (`get_info`, `get_balance`, `make_invoice`,
    `lookup_invoice`, `list_transactions`, `pay_invoice`, `notifications`),
    BIP-340 Schnorr, NIP-04, NIP-44 v2, and RFC 6455 WebSocket relay
    connectivity (including `.onion` relays over Tor SOCKS5) with zero external
    Go/npm/pip dependencies.
  - Connects directly to LND's local REST API (`https://127.0.0.1:8080`) using a
    scoped macaroon (`info:read`, `offchain:read/write`, `invoices:read/write`)
    and always requests private route hints (`private = true`).
  - Enforces a least-privilege `invoice` token scope (`NWC_HUB_PERMISSION=invoice`)
    for `nwc-lnurl`, resolving the known security limitation where the public
    LNURL service previously required a full admin token.
  - Applies `nix-bitcoin` `defaultHardening` systemd sandboxing to the NWC
    service and adds declarative sub-wallet provisioning via
    `services.sovran-nwc.wallets` / `services.albyhub.wallets`.

### Fixed

- NWC wallets no longer refuse payments they can afford. Alby Hub gates a send
  on the isolated balance *and* on `maxAmountSat`, a cumulative send cap that
  never renews. `create_wallet` set that cap to the initial funding amount, but
  sats received afterwards raised only the balance — so a wallet holding 30,000
  sats rejected a 12,000 sat payment with `QUOTA_EXCEEDED`, "not enough budget
  remaining". An isolated wallet cannot spend more than it holds, so the cap was
  redundant and is no longer set; `--limit-sats` now only funds the wallet.
- `create_wallet` fetches the app after the funding transfer, so `create`
  reports the funded balance instead of `0`.

- Fixed `electrs.service` startup failure on `electrs 0.12.0` (`Error: An unknown argument '--daemon-p2p-addr=127.0.0.1:8335' was specified.`):
  - Removed the obsolete `--daemon-p2p-addr` CLI flag from `modules/electrs.nix` (dropped upstream in `electrs 0.12.0` when block indexing moved to `bindex`).
  - Added `services.bitcoind.rest` (`rest=1` in `bitcoin.conf`) and enabled it automatically when `services.electrs.enable = true`, as required by `electrs 0.12.0` (`bindex`) for `/rest/blockhashbyheight/`, `/rest/headers/`, `/rest/block/`, `/rest/spenttxouts/`, and `/rest/blockpart/`.
  - Added `submitpackage` to `modules/bitcoind-rpc-public-whitelist.nix` for `electrs 0.12.0` package broadcast support.
  - Added a `preStart` check in `modules/electrs.nix` to detect and remove pre-`0.12.0` (`FixedPrefix.8` / format v0) RocksDB directories so upgrades from `electrs 0.10.x`/`0.11.x` automatically reindex instead of panicking on `Unsupported DB format (0 < 1)`.
- Expanded `services.bitcoind.rpc.users.btcpayserver.rpcwhitelist` in `modules/btcpayserver.nix` to inherit `public.rpcwhitelist` (`validateaddress`, `testmempoolaccept`, `signrawtransactionwithkey`, `getblockfrompeer`, `getindexinfo`, etc.) plus NBXplorer/wallet methods (`generatetoaddress`, `signrawtransactionwithwallet`, `createwallet`, `loadwallet`, `importdescriptors`, etc.), resolving `bitcoind` RPC whitelist warnings during `nbxplorer` `ScanRPCCapabilitiesAsync` / `SupportTxIndex` / `EnsureWalletCreated` startup checks.

### Added

- `tests/test_send_cap.py`.

### Upgrade notes

- Wallets created before this fix keep their cap, and can refuse payments while
  holding plenty of sats. Clear every one of them in a single paste — `0` makes
  Alby Hub skip the cap check, leaving the balance as the only limit. It applies
  to the next payment; nothing restarts and no pairing URI changes. The script is
  idempotent and skips wallets that are already uncapped.

  ```bash
  TOKEN=$(curl -s -X POST http://127.0.0.1:18080/api/unlock \
    -H 'Content-Type: application/json' \
    -d "{\"unlockPassword\":\"$(sudo cat /var/lib/albyhub/unlock-password)\",\"permission\":\"full\"}" \
    | python3 -c 'import sys,json;print(json.load(sys.stdin)["token"])')

  for pk in $(curl -s "http://127.0.0.1:18080/api/apps?limit=100" \
      -H "Authorization: Bearer $TOKEN" \
      | python3 -c 'import sys,json;[print(a["appPubkey"]) for a in json.load(sys.stdin)["apps"] if a.get("isolated") and a.get("maxAmountSat")]'); do
    curl -s -o /dev/null -X PATCH "http://127.0.0.1:18080/api/apps/$pk" \
      -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
      -d '{"maxAmountSat": 0}'
    echo "uncapped $pk"
  done
  ```

  `nwc-wallet list` also shows which wallets are affected: `spending_limit_sats`
  is the cap (`null` means uncapped) and `pubkey` is the `appPubkey` above.

  Alby Hub reserves `max(1%, 10 sats)` per payment, so the last ~1% of any
  wallet is not spendable in a single payment (30,000 sats tops out at 29,703).

## [1.1.0] - 2026-10-06

### Added

- Optional `services.lnd.lndconnect.grpcOnion` support, which publishes LND's
  gRPC listener through a dedicated Tor onion service and installs
  `lndconnect-grpc` for BitBanana-compatible QR/URI generation. The Sovran
  preset enables it by default while retaining the existing REST `lndconnect`
  command.

### Changed

- Expanded the README with direct Zeus and BitBanana LND setup, plus optional
  NWC wallet connections and the fixed, non-renewing `--limit-sats` send budget.

## [1.0.3] - 2026-10-01

### Changed

- Refreshed the locked `nixpkgs` revision from `44a91898` to `c59305ba`
  (`nixos-unstable`).
- Updated the Nixpkgs-provided Tor package from `0.4.9.12` to `0.4.9.13`.
- No Sovran module option/default or vendored application version changes.

### Upgrade notes

- No configuration migration is expected from this repo update. The refreshed
  Nixpkgs input may change transitive dependencies and trigger rebuilds.

## [1.0.2] - 2026-09-21

### Changed

- BTCPay Server and NBXplorer are now taken directly from the flake's `nixpkgs`
  input instead of a separately pinned `nixos-26.05` input. The unused
  `nixpkgs-stable` input has been dropped, and
  `services.btcpayserver.package` / `services.nbxplorer.package` now default to
  `pkgs.btcpayserver` / `pkgs.nbxplorer`. Set those options explicitly if you
  want to hold a specific build.
- The `overlays.default` / `overlays.sovran-bitcoin` overlay now provides only
  the Sovran packages (`rtl`, `mempool-backend`, `mempool-frontend`, `albyhub`,
  `nwc`); it no longer injects `btcpayserver` or `nbxplorer`.
- Updated the locked `nixpkgs` revision in `flake.lock`
  (`44a91898`, 2026-09-20).
- README, SECURITY.md and module comments updated to drop the pinned-package
  wording and the removed `nixosConfigurations.demo` output.

### Fixed

- Mempool frontend builds are non-interactive: Angular progress rendering is
  disabled (`--progress=false`) and the build runs with `CI=true TERM=dumb`,
  fixing the stalled-build loop that repeatedly emitted ANSI line-clear and
  cursor-up sequences to stderr.

### Removed

- The `nixosConfigurations.demo` flake output. The full-stack regtest demo is
  still evaluated by `checks.<system>.demo-system-eval`; to boot it as a VM,
  import `tests/demo.nix` from your own configuration.

## [1.0.1] - 2026-09-14

### Changed

- Updated Mempool from `3.2.1` to `3.3.1`.
- Updated pinned Nix packages and the flake lock file.

## [1.0.0]

- Initial tagged release.

[Unreleased]: https://github.com/naturallaw777/Sovran_Bitcoin/compare/1.2.2...HEAD
[1.2.2]: https://github.com/naturallaw777/Sovran_Bitcoin/compare/1.2.1...1.2.2
[1.2.1]: https://github.com/naturallaw777/Sovran_Bitcoin/compare/1.2.0...1.2.1
[1.2.0]: https://github.com/naturallaw777/Sovran_Bitcoin/compare/1.1.3...1.2.0
[1.1.3]: https://github.com/naturallaw777/Sovran_Bitcoin/compare/1.1.2...1.1.3
[1.1.2]: https://github.com/naturallaw777/Sovran_Bitcoin/compare/1.1.1...1.1.2
[1.1.1]: https://github.com/naturallaw777/Sovran_Bitcoin/compare/1.1.0...1.1.1
[1.1.0]: https://github.com/naturallaw777/Sovran_Bitcoin/compare/1.0.3...1.1.0
[1.0.3]: https://github.com/naturallaw777/Sovran_Bitcoin/compare/1.0.2...1.0.3
[1.0.2]: https://github.com/naturallaw777/Sovran_Bitcoin/compare/1.0.1...1.0.2
[1.0.1]: https://github.com/naturallaw777/Sovran_Bitcoin/compare/1.0.0...1.0.1
[1.0.0]: https://github.com/naturallaw777/Sovran_Bitcoin/releases/tag/1.0.0
