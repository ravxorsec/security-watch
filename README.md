# Security Watch

Host security monitoring for this Omarchy workstation.

It watches the system journal for suspicious activity, checks watched system
files against a SHA-256 baseline, refreshes free threat-intelligence feeds,
shows firewall and fail2ban state, and runs a weekly host health check.
Alerts go to desktop notifications and a bar panel.

## Layout

```
bin/       omarchy-security, omarchy-security-watch,
           omarchy-security-integrity, omarchy-health-check
config/    rules.conf, settings.conf, integrity.paths, intel.conf
systemd/   user units and timers for the watcher, integrity, intel,
           weekly summary and host health check
install.sh installs the files into the user session and enables the units
verify.sh  syntax, unit and live-state checks
```

## Install

```sh
./install.sh
```

The script copies `bin/*` to `~/.local/bin`, installs `config/*` to
`~/.config/omarchy-security` (it keeps existing config unless `FORCE=1`),
installs the user units to `~/.config/systemd/user`, reloads systemd, and
enables the watcher and timers.

The watcher reads the journal as the user. Add the user to the `systemd-journal`
group if `journalctl` cannot read the journal.

## Commands

```sh
omarchy-security                 # status, then a menu on a TTY
omarchy-security status [--json] # status only
omarchy-security scan            # replay this boot's journal through the rules
omarchy-security intel           # refresh the threat feeds now
omarchy-security files           # run the file-integrity check now
omarchy-security bans            # fail2ban status and banned addresses
omarchy-security firewall        # UFW rules and state
omarchy-security report          # all recorded alerts, oldest first
omarchy-security clear           # clear recorded alerts
omarchy-security toggle          # start or stop the watcher service
omarchy-security snooze [min]    # pause notifications
omarchy-security summary         # alert counts by ATT&CK technique (7 days)
omarchy-security ip <address>    # threat-intel verdict for one address
omarchy-security panel           # open the bar security panel
```

`omarchy-security` calls `pranto-security-menu` and `draxor` for two menu
entries (controls, warroom/aegis). Those live in the DRAXOR Arsenal
repository. The watcher, integrity check, intel refresh and status work
without them.

## Configuration

- `config/rules.conf` — journal rules: `id <TAB> severity <TAB> ATT&CK
  technique <TAB> title <TAB> extended regex`. 12 active rules.
- `config/settings.conf` — alert window, cooldowns, notification severity,
  snooze length, AbuseIPDB threshold, intel on/off.
- `config/integrity.paths` — paths watched by the integrity check.
- `config/intel.conf` — optional AbuseIPDB key. Local feeds (Spamhaus DROP and
  FireHOL level1) work without a key.

Apply config changes: `systemctl --user restart omarchy-security-watch`.

## State

State is under `~/.local/state/omarchy-security` (mode 700, alerts mode 600):

- `state.json` — snapshot the bar widget reads
- `alerts.tsv` — recorded alerts
- `integrity/baseline.tsv` — integrity baseline (173 entries)
- `intel/` — cached threat feeds

State is not tracked in git. Delete the state directory to start fresh.

## File integrity

```sh
omarchy-security-integrity            # check against the baseline
omarchy-security-integrity --baseline # write a new baseline
omarchy-security-integrity --quiet    # silent unless something changed
```

After a package or system update changes watched files, review the list and
run `--baseline` to accept the new state. This was done on 2026-12-27 after the
Omarchy update of 2026-12-10 changed 32 system unit and PAM files.

## Verify

```sh
./verify.sh
```

It checks bash syntax of all scripts, validates the systemd units, and checks
the live state: watcher active, timers enabled, alerts 0, integrity clean.

## Safety

This is defensive monitoring only. It does not collect credentials, block
traffic by itself, or remove data.
