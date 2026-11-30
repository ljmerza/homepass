# Security Policy

## Supported versions

Only the latest release gets security fixes. If you're on an older version, update first and check
whether the issue still reproduces.

## Reporting a vulnerability

Please don't open a public issue, discussion or pull request for a security problem.

Report it privately through GitHub instead. Go to the
[Security tab](https://github.com/ljmerza/homepass/security) and click **Report a vulnerability**,
or open the [advisory form](https://github.com/ljmerza/homepass/security/advisories/new) directly.
Only you and the maintainers can see the report.

Helpful things to include

- the HomePass version, and whether it runs as the Home Assistant add-on or as a standalone Docker
  container
- whether it sits behind a reverse proxy or tunnel, and which one
- steps to reproduce, or a proof of concept
- what an attacker gets out of it, for example admin access, control of an entity the guest link
  doesn't include, or a guest link that keeps working after it should've stopped

I'll reply on the advisory once I've had a look. If the report holds up I'll work on a fix in a
private fork, publish the advisory with the release that fixes it, and credit you unless you'd
rather I didn't.

## Scope

HomePass hands out links that control a Home Assistant install, so these are the things that matter
most

- getting into the admin dashboard or the `/api/v1` API without valid credentials
- a guest link reaching an entity, or calling a service, outside what the link allows
- a guest link that still works after it's expired, been revoked or used up, or outside its
  schedule
- getting around a link's PIN, device binding, IP or country allowlist, home network check or
  proximity check
- XSS or other injection through anything shown on a guest page
- leaking the Home Assistant token or another link's details

Out of scope

- issues in Home Assistant, the Supervisor or other add-ons themselves. Report those to the
  Home Assistant project
- anything that needs an admin who is already logged in to HomePass or Home Assistant
