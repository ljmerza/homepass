# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

HomePass is a fork of [Rohithkadaveru/ha-pass](https://github.com/Rohithkadaveru/ha-pass),
unmaintained upstream since April 2026. Releases up to and including 0.2.4 are
upstream's; 0.3.0 is the first release from this fork.

## [Unreleased]

### Security

- **The dashboard's login screen no longer shows how HomePass is set up.** `/admin/dashboard` is both the login screen and the dashboard, so it is served to anyone, and it used to embed the home network ranges, the Guest URL and whether the API and country allowlist are available before anyone signed in. Those are now only filled in for a signed-in admin, and signing in reloads the page to pick them up.
- **Narrower default for Trusted Proxies in add-on mode.** Left empty, it trusted all of Home Assistant's internal network (`172.30.32.0/23`), including its gateway `172.30.32.1`, which is the host. Anything that reaches the published port through the host arrives from that address, for example a connection relayed by Docker's userland proxy, so in those setups a guest could set `X-Forwarded-For` to any address and get past the IP and country allowlists, the home-network check and rate limits. The default is now Supervisor ingress (`172.30.32.2`) and the add-on range (`172.30.33.0/24`), which still covers NGINX Proxy Manager and Cloudflared. If your reverse proxy runs on the host network, add `172.30.32.1/32` to **Trusted Proxies**; until you do, guests behind it all show as `172.30.32.1`, and HomePass logs a warning naming it.

## [1.5.1] - 2026-11-30

### Security

- **Admin access without a login in add-on mode.** HomePass treats a request carrying an `X-Ingress-Path` header as coming through the Home Assistant sidebar and skips the admin login for it. In add-on mode it believed that header from anyone, and the add-on also publishes port 5880 for guest links, so anyone who could reach that port (the LAN, or the internet if it is forwarded or tunnelled for guests) could open the admin dashboard and admin API by sending the header. The header is now only believed when the request comes from Supervisor ingress itself (`172.30.32.2`, the only address Home Assistant documents for ingress), and in add-on mode uvicorn no longer rewrites that address from `X-Forwarded-For`. The sidebar works as before. Standalone Docker installs were not affected. Update if you run the add-on. The same fix was proposed upstream in [Rohithkadaveru/ha-pass#26](https://github.com/Rohithkadaveru/ha-pass/pull/26).
- **`target` is stripped from guest commands.** A guest command's `data` already had `entity_id`, `device_id`, `area_id`, `floor_id` and `label_id` removed before it reaches Home Assistant. A nested `target` is now removed too. Home Assistant's REST service call does not read `target` today, so this is hardening rather than a fix.

### Added

- **Security policy.** `SECURITY.md` says how to report a vulnerability privately, through GitHub's private vulnerability reporting, which is now turned on for this repository.

## [1.5.0] - 2026-11-09

### Added

- **Compare sensors on a history graph.** When a link shares the history of two or more sensors with the same unit, the guest's chart now lists the others under it. Tapping one draws it on the same chart in its own colour, up to 6 at once, and the rows show each sensor's value as the guest drags along the chart. Gaps stay gaps on every line. The guest's browser remembers which sensors they compare, per link, so the combined chart opens from any of them next time. Nothing to set up and nothing new on the server: it uses the sensors that already have **Show history graph** ticked, each line is one request to the existing history route, and a sensor with nothing to compare with looks the same as before. Requested on [#20](https://github.com/ljmerza/homepass/pull/20).

## [1.4.0] - 2026-10-29

### Added

- **Sensor history graphs.** A sensor on a link can now show its history to the guest. Tick **Show history graph** in the sensor's options when creating or editing the link. It is off by default, so existing links look the same. The guest taps the sensor to open a chart of the last 6 hours, 24 hours or 7 days from Home Assistant's recorder, and can drag along the line to read a value at any time. Gaps where the sensor was unavailable stay gaps. Only sensors with the option ticked are served, by a new `GET /g/{slug}/history/{entity_id}` route. Long ranges are averaged down to 500 points, results are cached for a minute, and each link may ask 30 times a minute. The chart uses [uPlot](https://github.com/leeoniya/uPlot) 1.6.32 (MIT), shipped in `static/` and only downloaded the first time a guest opens a chart. No database migration: the option rides in the existing per-entity options, so the admin and public APIs accept `show_history` there too.

## [1.3.0] - 2026-10-27

### Added

- **More color settings, and a better dark mode.** Settings now has seven optional colors besides Primary and Background: **Secondary**, **Accent**, **Card** and **Text** for light mode, and **Dark Background**, **Dark Card** and **Dark Text** for dark mode. Each is blank by default and worked out from the others, so nothing changes unless you set one. They are also add-on options and `BRAND_SECONDARY`, `BRAND_ACCENT`, `BRAND_SURFACE`, `BRAND_TEXT`, `BRAND_DARK_BG`, `BRAND_DARK_SURFACE` and `BRAND_DARK_TEXT` environment variables. The dashboard shows a light and a dark sample as you edit, shows the color a blank field currently resolves to, and warns about text that is hard to read. Tick **Auto** on a field to hand it back.
- **Link branding.** Give each link its own logo, title and eyebrow text, and optionally its own colors, from the create form or the new **Branding** button on its card. They replace the icon, label and app name in the guest page's header. Adds a database migration (016), a `branding` field to the admin and public APIs, and logo upload and delete to the public API. See [Link branding](DOCS.md#link-branding).

### Changed

- **Derived colors are chosen for contrast.** With a custom Background or Primary, dark mode used to be that background mixed toward black, which made the page, cards and borders almost the same color. Dark mode now steps from page to card to border, text colors are pushed lighter or darker until they are readable (a dark Background now gets light text), and the secondary and accent colors are picked to sit with the Primary and stay readable in both modes. Button text turns dark when the Primary is too pale for white. The default colors are unchanged.

## [1.2.0] - 2026-10-23

### Added

- **Show remaining uses.** A use-limited link can now keep a "N uses left" counter on the guest page. Turn on **Show remaining uses to the guest** when creating the link or under **Schedule**. It is off by default, so existing links look the same, and it has no effect on links without a use limit. Adds a database migration (013) and a `show_remaining_uses` field to the admin and public APIs.
- **Welcome text and guest info text.** A new **Welcome text** setting in the dashboard's **Settings** shows the same message at the top of every guest page, and each link can carry its own **Guest info text** (a door code, where to park, who to call), set in the create form or later with the new **Guest info** button on the link's card. The two share a card at the top of the guest page, or tick **Show in the footer instead** to give the link's text a box of its own at the bottom of the page. The guest can collapse the top card to a one-line strip with **Collapse** and open it again with **More**. It only changes on a tap, the browser remembers the choice per link, and the card opens again when its text changes. Web links (`https://`), email addresses and phone numbers in either text become tappable; a small set of formatting tags (bold, italic, underline, strike, small, highlight, headings, lists and `<font color>` with a checked colour) is shown as formatting, and any other tag, attribute or entity is shown exactly as typed. The collapsed strip shows only the text's first line, with its formatting, cut off with an ellipsis if it is too long. Open guest pages reload on their own when a link's info text or footer setting is changed from the dashboard or the API, and every open guest page reloads when the welcome text or the Phone region is changed in **Settings**; a collapsed card opens again because its text changed. Changes made through the `WELCOME_TEXT` or `PHONE_REGION` environment variables take effect after a restart. Phone numbers are recognised with the `phonenumberslite` library, a new dependency, in the country set by the new **Phone region** setting, or else Home Assistant's country or time zone. **Duplicate** copies a link's text. Adds a database migration (014) and `info_text` and `info_text_in_footer` fields to the admin and public APIs (create, update, duplicate and responses).
- **Section headings.** The guest page's section headings ("Lights", "Switches", "Locks") can now be renamed per link, and guests can collapse them. Once entities are chosen, the create and **Edit Entities** forms show a **Section headings** list with one row per section on the link: type a name to replace the heading, or leave it blank to keep the usual one, and tick **Don't allow collapsing** to keep that section always open. The guest can tap a heading to collapse its section and tap it again to open it. This lasts only while the page is open: every visit, and every reload, starts with all sections open, and nothing is stored in the browser. A section with **Don't allow collapsing** ticked shows its heading as plain text with nothing to tap. Open guest pages reload on their own when a link's headings change, from the dashboard or the API. **Duplicate** copies them. Entity templates do not. Adds a database migration (015) and a `group_headings` field to the admin and public APIs (create, update, duplicate and responses).

### Changed

- **Switches and helper toggles share one section.** The guest page used to draw a separate "Switches" heading for switches and another for `input_boolean` helpers, and the same for "Buttons" (`button` and `input_button`) and "Date & Time" (`datetime` and `input_datetime`). Each pair is now one section under one heading, sorted together by name, the way the dashboard's picker already grouped them.

## [1.1.1] - 2026-09-30

### Fixed

- **Guest URLs with a path prefix.** When the configured Guest URL includes a
  path prefix, guest pages now use it for assets, API calls, redirects, cookies
  and the PWA manifest without treating those visits as Home Assistant Ingress.

## [1.1.0] - 2026-09-28

### Added

- **Absolute expiry.** Creating, extending or renewing a link takes either a
  duration or an exact end time (`expires_at`). The renew dialog's custom date
  is now the end you picked, not a duration re-anchored to a pending start.
- **Weekly access windows.** Limit a link to recurring days and times — say
  Tue/Thu 09:00–13:00 — with overnight windows supported. Evaluated in Home
  Assistant's time zone, or the new **Time Zone** option. Enforced on every
  guest endpoint; outside a window the page shows a countdown, a live page and
  its camera streams close when the window ends, and a link whose zone can't be
  read refuses (fails closed).
- **Single-use and N-use links.** A use is one guest command Home Assistant
  accepted, claimed atomically and refunded if HA fails. Opening the link — or a
  chat app building a preview of it — never spends a use. A spent link answers
  "Link Already Used"; Renew gives it its uses back.
- **Schedule editing.** A **Schedule** button on each card changes start, end,
  weekly times and use limit after creation, and open guest tabs re-check.
  The create form's timing is now three modes: single use, no expiry, or a
  period with optional weekly times.
- **Links without PIN.** A PIN-protected link can hand out extra
  `/g/<slug>?c=<code>` links (or QR codes) that skip the keypad and nothing
  else. Codes are 192-bit, shown once, stored hashed, accepted on the page only,
  and revocable or rotatable one at a time; revoking one signs out the devices
  it let in. Changing the PIN or rotating the link retires them all.
- **Remember PIN, per link.** Off, a correct PIN lasts only until the guest
  closes their browser. Turning it off signs out remembered sessions.
- **Lock a link to one device.** Optional. The first browser to tap "Use this
  device" owns the link; every other device is refused on every guest endpoint.
  Opening the link never claims it, so chat-app previews can't. **Unbind
  Device** lets the next device claim it; Rotate Link releases it too.
- **Home-network-only controls.** With the new **Home Network Ranges** option
  set, individual entities can be marked usable only from the home network.
  Locks, covers and buttons are pre-ticked when added. Viewing is never gated.
- **Country allowlist, per link.** Restrict a link to visitors from chosen
  countries using an offline DB-IP Lite database baked into the image (IP
  Geolocation by DB-IP, CC BY 4.0). Home-network addresses pass; addresses the
  database can't place are refused.
- **Public REST API.** Optional, off by default: **Enable API** plus an **API
  Token** (min 32 characters) serves `/api/v1` for automations and Node-RED,
  authenticated by `X-API-Key` and rate-limited per IP. It covers every token
  action and field the dashboard has — create, edit, schedule, revoke, renew,
  activate, rotate, duplicate, unbind and links without PIN — through the
  dashboard's own handlers. A self-hosted Swagger UI at `/api/docs` runs under
  the unchanged CSP and needs a dashboard login.
- **Settings from the dashboard.** App name, contact message, brand colours,
  Guest URL and access-log retention can be overridden from a **Settings**
  dialog without a restart; reverting hands control back to the add-on option.
- **Sidebar guest links follow the real port.** Under ingress with no Guest
  URL, links use the host port Supervisor maps to 5880 and the host's name, and
  the dashboard warns when that port is not published.
- **Entity suggestions.** "Doors & locks" and "Lights" chips in the create
  picker add likely entities for review; nothing is selected until pressed.
- **Remember me on the admin login.**
- **Trusted Proxies option.** Comma-separated CIDRs of reverse proxies allowed
  to report the visitor's address. Empty trusts Home Assistant's internal
  network in the add-on, and loopback only standalone. See Security below.
- **Guest pages in the 24 official EU languages**, picked from the browser, and
  the admin dashboard in English and Spanish with a per-browser language pin
  (Settings → Language). Catalogues other than English and Spanish are machine
  translated and unreviewed — corrections welcome.

### Changed

- **Duplicate carries more.** A copy keeps the source's timing mode, use limit,
  weekly times and length (starting now), remember-PIN, device-lock setting and
  country allowlist. The PIN, the start date, a device claim and links without
  PIN are never copied.
- **Guest gates run in one documented order:** dead link → IP allowlist →
  country → PIN (or a link without PIN) → device lock → schedule, then
  home network → proximity on commands.

- **Guest cards redesigned** in the Home Assistant Mushroom style: borderless
  cards with a round icon coloured by what the entity is doing (a locked lock
  green, an unlocked one red, a colour bulb its own colour), and plain section
  headings. Every control works as before.
- **Duplicate from the dashboard keeps per-entity settings**, including the
  proximity and home-network requirements, so a copy is never looser than its
  source.

### Security

- **`X-Forwarded-For` is only believed from trusted proxies.** It was taken
  from any caller, leftmost entry first, so a request could claim any address
  and pass the IP allowlist, the country allowlist and the home-network check,
  or dodge the rate limits. The header is now used only when the connection
  comes from a trusted proxy, read right to left across every header line. If
  your reverse proxy is not on Home Assistant's internal network or loopback,
  add it to **Trusted Proxies**, or every guest behind it will appear to come
  from the proxy (HomePass logs a warning naming the address).
- **Open streams and camera views now end when a device is signed out.**
  Changing the PIN, turning Remember PIN off, or revoking a link without PIN
  used to leave an already-open live view running until it reconnected. Guests
  are told immediately, and open streams re-check access every 30 seconds.

### Migrations

- Four new migrations (009–012): token timing columns, the
  `token_access_codes` table and `remember_pin`, device-binding / country /
  home-network columns, and the `app_settings` table. Existing tokens behave
  exactly as before.

## [1.0.2] - 2026-09-22

### Fixed

- **Guest icons rendered as plain words once the service worker was active.**
  The worker is served with the app's CSP, and a worker's `fetch()` is governed
  by `connect-src`, which was `'self'` only. Its cache-first handler for
  `fonts.googleapis.com` / `fonts.gstatic.com` was refused, so Material Symbols
  never loaded. Both hosts are now allowed in `connect-src`.
- **Local builds shipped a byte-identical service worker.** Without a `GIT_SHA`
  build arg, `sw.js` was always stamped `homepass-dev`, so browsers never
  installed an updated worker. The cache version now includes a build timestamp.
- **HomePass stayed down if Home Assistant wasn't up yet at startup.** A single
  failed connectivity check aborted startup, which is common after a host
  reboot. The check now retries every 5 seconds for up to 5 minutes.

## [1.0.1] - 2026-09-20

### Fixed

- **The guest service worker never controlled anything.** It was registered as
  `/static/sw.js`, and a worker's scope defaults to its own directory, so its
  scope was `/static/` — which does not cover the guest pages at `/g/<slug>`.
  No page was ever controlled, the fetch handler never ran, and the offline PWA
  shell has been inert since it was added. The worker is now served from
  `/g/sw.js` with scope `/g/`. It stays unregistered under Home Assistant
  ingress, as before. A guest who already has the old registration keeps it as
  an inert phantom entry; nothing needs clearing by hand.
- **Static assets could be served stale after an upgrade.** `dist.css`, the JS
  files and the PWA manifest's icon URLs carried no version, and the app sends
  no `Cache-Control` header, so browsers applied heuristic freshness and could
  keep an old copy without revalidating. Every static URL now carries a
  `?v=<build>` that changes with the build. The service worker's cache lookup
  ignores the query string, so the install-time precache still matches rather
  than silently falling through to the network on every load.

### Added

- `icon.png` and `logo.png` for the Home Assistant add-on store, plus this
  changelog, which Supervisor renders on the add-on page.

### Documentation

- `README.md` and `DOCS.md` now describe what the project actually does. The
  rate limit was documented as "30 req/min per token", a figure matching no
  constant in the codebase; the real limits are a 300/min burst plus a
  3000/hour sustained cap on commands. Controllable domains went from 8
  documented to 20, read-only from 2 to 4 (`camera` and `schedule` were
  undocumented), and the `PORT` environment variable was missing entirely.

## [1.0.0] - 2026-09-20

First release under the **HomePass** name.

### Breaking changes

Read these before upgrading — each one requires action or causes a one-time reset.

- **Add-on slug renamed `ha-pass` → `homepass`.** Home Assistant keys an add-on's
  identity *and* its `/data` directory off the slug, so Supervisor treats this as
  a new add-on: uninstall the old one, install this, and copy `/data` across
  manually or you lose every token, PIN and access log. Docker Compose users are
  unaffected.
- **Activity event renamed `ha_pass_activity` → `homepass_activity`.** Any
  automation triggering on the old name stops firing silently. Update its trigger.
- **Session cookies renamed.** Admin and guest PIN sessions are re-established
  once on first visit; guests with a saved PIN session re-enter their PIN.
- **Add-on image and repository URLs now point at this fork.** They previously
  pointed at upstream, so an add-on install pulled upstream's image rather than
  this one.

### Added

- **13 new entity domains** — `alarm_control_panel` (arm home/away/night +
  disarm; `alarm_trigger` deliberately excluded), `button`, `time`, `datetime`,
  `group`, and the Home Assistant helpers `input_number`, `input_text`,
  `input_select`, `input_datetime`, `input_button`, `counter`, `timer`, plus
  read-only `schedule`.
- **Optional per-token PIN.** Stored bcrypt-hashed and write-only. Enforced on
  *every* guest endpoint including both camera routes, with rate-limited attempts
  and constant-time comparison. Sessions are signed with a key derived from the
  token's own hash, so changing or clearing the PIN invalidates them.
- **Per-entity proximity requirement.** Gate an individual entity behind the
  guest being inside HA's `zone.home` — a door relay can be gated without gating
  the living-room lamp. Fails closed if the zone can't be read. The geolocation
  API is never referenced on a page whose token has no gated entity. A soft gate:
  the browser self-reports its position.
- **Colour control for lights**, opt-in per entity: an RGB wheel and a warm–cool
  temperature slider, with server-side payload validation.
- **Scheduled "valid from" start times.** Share a link days before check-in;
  expiry anchors to the start rather than to creation. Pending guests see the
  real card list greyed out with a live countdown and no access to real Home
  Assistant state, and the page unlocks over SSE without a manual reload.
  Includes an admin "Activate Now".
- **Entity templates, label filtering and slug rotation.** Save a named entity
  selection, filter the picker by HA label and bulk-add, and rotate a token's
  slug while keeping its entities, expiry, PIN and history.
- **Multi-window rate limiting** — a burst allowance plus a sustained hourly cap,
  with bucketed counters.
- The guest URL under the QR code is an openable link rather than inert text.

### Fixed

- **The guest PWA never worked behind Home Assistant ingress.** Its state,
  stream, command and camera URLs were root-absolute while static assets used the
  ingress base path, so every API call 404'd behind the Supervisor proxy.
- **A non-admin `HA_TOKEN` logged a warning on every single guest request,
  forever.** Home Assistant restricts `POST /api/events/` to admins, so activity
  events were refused while commands worked. The refusal is now explained once,
  actionably, and retried hourly. The logbook channel is unaffected and latches
  separately.
- Tailwind never scanned `static/domains.js`, so every domain colour was compiled
  out of the stylesheet.

### Removed

- The unused `rate_limit_rpm` column, which implied per-token limits were
  configurable.

### Changed

- CI moved onto [ljmerza/misc-actions](https://github.com/ljmerza/misc-actions):
  shared test, Docker build/push, provenance attestation and PR-image cleanup.
- **The test suite now runs in CI.** It never did before. Test count grew from
  **155 to 448**.

## [0.3.0] - 2026-09-19

First release from this fork.

### Added

- Camera streaming. `camera` joins the read-only domains and two guest endpoints
  relay frames from Home Assistant — a JPEG still and an MJPEG passthrough —
  without ever handing the guest an HA URL or token. Live views are capped per
  token rather than rate-limited per minute; stills use a separate limiter key.
- Per-token entity display overrides, so a guest sees the name you choose rather
  than the entity's `friendly_name`.

### Fixed

- Entity picker search only filtered the Available list, so searching appeared to
  do nothing to entities already on the token. Both lists now use the filtered
  set, with an "N of M" header and an empty state.
- Editing the middle of the picker's search box jumped the caret to the end on
  every keystroke.
- Search, sort and guest tile order now resolve a name the same way the UI
  displays it — display name, then `friendly_name`, then `entity_id` — so a
  renamed entity is findable by its new name.

### Changed

- The picker's filter chips are derived from `DOMAIN_ORDER` instead of a
  hand-maintained list, which had left camera entities reachable only by search.

## [0.2.4] - 2026-04-27

### Added

- Guest activity logging: activity events and Logbook entries for page loads and
  successful commands, plus a recent-activity panel with expandable history in
  the admin dashboard.

## [0.2.3] - 2026-04-26

### Added

- Duplicate action for tokens.

## [0.2.2] - 2026-04-26

### Added

- Read-only sensor support.
- Lock open support.

### Changed

- Expired tokens are retained rather than dropped, so they can be renewed.

## [0.2.1] - 2026-03-15

### Fixed

- QR codes were not scannable by the Android camera app: added the 4-module quiet
  zone required by ISO 18004, removed the rounded corner that clipped the finder
  patterns, scaled the canvas to `devicePixelRatio`, and switched to pure black
  for contrast.

## [0.2.0] - 2026-03-15

### Added

- **Home Assistant add-on support** — `config.yaml`, `repository.yaml`, `DOCS.md`,
  translations and `run.sh`, with ingress-aware routing, ingress auth bypass (HA
  sidebar access with no separate login) and a CSP that allows the ingress iframe.
- Runtime theme system: the `BRAND_BG` and `BRAND_PRIMARY` env vars derive the
  full colour palette, dark mode included, and override the compiled Tailwind
  defaults.
- CI syncs the add-on version in `config.yaml` from the pushed git tag.

### Changed

- Soft revoke moved from `DELETE /tokens/{id}` to `POST /tokens/{id}/revoke` and
  is now idempotent; hard delete took over `DELETE /tokens/{id}`.
- `theme-color` meta tags follow the configured background instead of a hardcoded
  value.

### Security

- Guest commands could bypass the entity allowlist via HA `label_id`; it is now a
  forbidden data key.
- Raw Home Assistant responses are no longer forwarded to guests, and error
  details are generic, so HA status codes and backend identity no longer leak.
- The `X-Ingress-Path` header is only trusted when a `SUPERVISOR_TOKEN` is
  present, preventing header spoofing.
- All 410 responses share one "Access unavailable" detail, preventing slug
  enumeration.

## [0.1.0] - 2026-02-26

Initial upstream release: a Home Assistant guest access proxy offering
time-limited, scoped device control through shareable links, with no HA accounts
needed.

### Added

- Scoped, expiring guest tokens and an admin dashboard to create, revoke and
  extend them.
- Guest PWA with live state over SSE.
- Service allowlist, per-token rate limiting and IP allowlisting.

[1.0.2]: https://github.com/ljmerza/homepass/compare/v1.0.1...v1.0.2
[1.0.0]: https://github.com/ljmerza/homepass/compare/v0.3.0...v1.0.0
[0.3.0]: https://github.com/ljmerza/homepass/compare/v0.2.4...v0.3.0
[0.2.4]: https://github.com/ljmerza/homepass/compare/v0.2.3...v0.2.4
[0.2.3]: https://github.com/ljmerza/homepass/compare/v0.2.2...v0.2.3
[0.2.2]: https://github.com/ljmerza/homepass/compare/v0.2.1...v0.2.2
[0.2.1]: https://github.com/ljmerza/homepass/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/ljmerza/homepass/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/ljmerza/homepass/releases/tag/v0.1.0
