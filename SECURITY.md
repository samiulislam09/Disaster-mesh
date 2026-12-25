# Security policy

DisasterMesh is experimental and has not been independently audited. Its
known weaknesses are documented in [docs/security.md](docs/security.md) and
[docs/threat-model.md](docs/threat-model.md); items listed there as "Open" or
"Not provided" are known and do not need to be reported privately.

## Reporting a vulnerability

Please do **not** open a public issue for anything that could put users at
risk.

Use GitHub's private vulnerability reporting for this repository
(Security → Report a vulnerability). If that is unavailable, contact the
maintainers privately through the contact listed on the repository profile
and ask for a secure channel before sending details.

Include what you can of:

* affected component (mobile app, protocol, simulator) and version or commit;
* what an attacker can achieve and what they need (radio range, a modified
  client, physical access);
* steps or a proof of concept;
* whether the specification or only an implementation is affected.

## What to expect

This is a volunteer project without a response-time guarantee. We aim to
acknowledge a report within a week, to agree a disclosure date with you, and
to credit you unless you prefer otherwise.

## In scope

* Reading or altering private messages without the recipient's key.
* Forging messages, acknowledgements, or SOS updates and cancels.
* Bypassing peer authentication.
* Crashes or resource exhaustion from received data.
* Leakage of private keys or message content into logs, backups or
  diagnostics.
* Disagreement between the two implementations that an attacker can exploit.

## Supported versions

Only the latest commit on `main` until a first release is tagged.
