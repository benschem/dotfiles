# Maintenance jobs

Scheduled cleanups live in `bin/`, with their schedules in `LaunchAgents/` (macOS) and `systemd/` (Linux). Both setup scripts glob those directories, so adding a job means dropping the files in and re-running. No script edits.

## Keep the Docker build cache in check

BuildKit's build cache will happily eat tens of gigabytes. It's happened.

To guard against it, set a size cap by symlinking `buildkitd.toml` to `~/.config/buildkit/`. BuildKit's garbage collector is on by default, but its ceiling is proportional to disk size, which is far too generous. This pins it to 8 GB and raises `minFreeSpace` so it backs off hard when the disk gets tight.

The catch is that Kamal gives you no way to pass this config: `driver_options` in `kamal/commands/builder/base.rb` is hardcoded. But `kamal/cli/build.rb` only creates a builder when `inspect_builder` fails, so a builder that already exists gets adopted, config and all. Create it by hand once:

```zsh
docker buildx create --name kamal-local-docker-container \
  --driver docker-container \
  --config ~/.config/buildkit/buildkitd.toml
```

Confirm the policy took with `docker buildx inspect --bootstrap <name>`. The GC Policy rules should show the capped numbers, not the disk-proportional defaults.

A weekly prune (`bin/prune-buildx-cache.sh`) runs Sundays at 11am and drops everything in the cache untouched for 30 days across every builder. This exists because `buildkitd` only runs while the Docker daemon does, so a machine that hasn't started Docker in months never garbage collects anything. When there's no daemon the script skips quietly instead of waking one on a timer.

The script is the same everywhere; only the scheduler differs.

On macOS it's `LaunchAgents/dev.benschem.prune-buildx-cache.plist`, registered by `setup.sh` behind a `Darwin` check. Logs to `~/Library/Logs/prune-buildx-cache.log`.

```zsh
launchctl kickstart -k gui/$(id -u)/dev.benschem.prune-buildx-cache   # run now
launchctl bootout gui/$(id -u)/dev.benschem.prune-buildx-cache        # disable
```

On Debian, Ubuntu and Fedora it's `systemd/prune-buildx-cache.{service,timer}`, symlinked into `~/.config/systemd/user/` and enabled by `setup-server.sh`. Logs to `~/.local/state/prune-buildx-cache.log` (the XDG state dir, same on all three).

```bash
systemctl --user start prune-buildx-cache.service    # run now
systemctl --user list-timers prune-buildx-cache      # when does it next fire
systemctl --user disable --now prune-buildx-cache.timer
```

Watch out for lingering. User timers only fire while you have a session, and on a headless box you're normally logged out, so without `loginctl enable-linger $USER` the timer silently never runs. `setup-server.sh` enables it (needs sudo).

Also set `Persistent=true`. systemd doesn't catch up on missed runs by default the way launchd does. With it, a box that was off on Sunday prunes at next boot.

`journalctl --user -u prune-buildx-cache` will be nearly empty, because the script redirects its own output to the log file above instead of stdout.

No systemd? A weekly cron line does the same job, minus the catch-up:

```bash
(crontab -l 2>/dev/null; echo "0 11 * * 0 \$HOME/.local/bin/prune-buildx-cache.sh") | crontab -
```

If disk space vanishes, look at the builders: a `docker-container` driver builder keeps its cache inside its own state volume, so it is invisible to `docker system df` and untouched by `docker system prune -a`. Check it directly with `docker buildx du --builder <name>`.

## Keep the Neural Engine cache in check

macOS caches compiled Neural Engine model bundles in directories named `com.apple.e5rt.e5bundlecache`. The copy belonging to `mediaanalysisd`, the daemon that scans Photos for faces, objects and scenes, grows without ever evicting. In August 2026 it hit 17 GB but it was back to 8 GB within two days.

`bin/prune-ane-cache.sh` clears every copy, but only when the total exceeds 5 GB. The threshold is there because deleting the cache forces Photos to re-analyse, which means fan noise and battery drain. That isn't worth paying to reclaim a few hundred megabytes. Scheduled Sundays at 11:15am by `LaunchAgents/dev.benschem.prune-ane-cache.plist`. Logs to `~/Library/Logs/prune-ane-cache.log`.

It needs Full Disk Access to work unattended. macOS TCC protects app container data: a process without the grant can `stat` the mediaanalysisd cache but not traverse it, so `find` silently omits it. Terminal normally has the grant; launchd agents don't. Left unhandled, the scheduled run would report a confident "under threshold" while 8 GB sat there, so the script probes for this first and exits 1 with a `BLIND:` message instead of giving a false all-clear.

The script targets Apple-internal paths with no stability guarantee, so if macOS ever renames or moves the cache it will quietly find nothing. It can't tell that apart from the normal post-clean state, since macOS recreates these lazily and zero is expected for a while after a successful run. So it logs the ambiguity: if `no directories named ... found` keeps appearing for weeks while you're using Photos, the path has moved and this needs updating.

To make it actually run, either grant Full Disk Access to the program launchd uses to run it (the shell), which works but is a broad grant applying to everything else that program runs, or run it by hand from a Terminal that already has the grant. If you go the second way the scheduled job becomes a weekly reminder, logging `BLIND:` and exiting 1 until you do.

```zsh
prune-ane-cache.sh                                                 # run now
launchctl kickstart -k gui/$(id -u)/dev.benschem.prune-ane-cache   # test the scheduled path
```
