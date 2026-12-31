# Reference

## Commands and flags

| Command or flag | What it does |
|---|---|
| `undermind start` | Run the Procfile |
| `undermind check` | Validate the Procfile, schedules and flags, and show each job's next run |
| `undermind status` | List processes and jobs. Exit 0 only if all required processes run |
| `undermind restart NAME` | Stop and start one process or instance |
| `undermind run JOB` | Run one cron job now |
| `-f, --procfile PATH` | File to run (default `Procfile`) |
| `--only a,b`, `--except a,b` | Run only these, or skip these |
| `--scale web=2,worker=3` | Instances per process (default 1) |
| `--no-port` | Leave `PORT` as inherited |
| `--before NAME` | Run to completion first. A failure aborts startup |
| `--can-die a,b` | These can exit without stopping the rest |
| `--cron "NAME=SCHEDULE"` | Run an entry on a schedule. Repeat it for more jobs |
| `--no-cron` | Do not start scheduled jobs |
| `--cron-tz ZONE` | Time zone for schedules, as a name or the full path of a zone file (default `TZ`, else UTC) |
| `--cron-timeout SECONDS` | Stop a job that runs longer (at least 1, default no limit) |
| `--shell auto\|sh\|none` | How to run commands (default `auto`: `/bin/sh` if it exists) |
| `--grace SECONDS` | Wait between stop and kill (default 8) |
| `--log text\|json\|raw` | Log format (default `text`) |
| `--socket PATH` | Control socket (default `/tmp/undermind.sock`) |

The flags from `-f` down to `--log` work with `start` and `check`. `--socket` also works with `status`, `restart` and `run`. Each flag has an environment variable, such as `UNDERMIND_NO_CRON=1`. A flag wins over its variable.

## Schedules

A schedule has five fields (minute, hour, day of month, month, day of week), such as `0 3 * * *`, or is one of these presets. Upper and lower case are the same.

| Preset | Runs | Same as |
|---|---|---|
| `@hourly` | At the start of every hour | `0 * * * *` |
| `@daily`, `@midnight` | Every day at 00:00 | `0 0 * * *` |
| `@weekday`, `@weekdays` | Monday to Friday at 00:00 | `0 0 * * 1-5` |
| `@weekend`, `@weekends` | Saturday and Sunday at 00:00 | `0 0 * * 0,6` |
| `@weekly` | Sunday at 00:00 | `0 0 * * 0` |
| `@monthly` | The first day of the month at 00:00 | `0 0 1 * *` |
| `@yearly`, `@annually` | January 1 at 00:00 | `0 0 1 1 *` |

## Limits

- A `scratch` image has only UTC unless you add the time zone files.
- When clocks go back, a schedule whose minute or hour starts with `*`, or `@hourly`, also runs in the repeated hour. Other schedules run once.
- HUP, USR1 and USR2 also reach the `/bin/sh` that runs a command. Some shells stay even for one command and die of these signals, which counts as the process exiting. Start the process with `exec`, and do not send these signals to a pipeline.
- Replicas do not coordinate cron. Set `--no-cron` on all but one replica.
- Jobs missed while Undermind was down or the machine slept are not run later.
- Processes are not restarted automatically. Let Docker or Kubernetes restart the container.
- `status`, `restart`, `run` and health checks need the control socket. In an image without `/tmp`, create it or set `--socket`.
- Do not use `docker run --init`. Undermind must be PID 1 to reap orphans.
- Undermind does not balance traffic. More than one `web` instance needs a proxy.
- Intel macOS is best effort. With Blood 0.0.20 it does not cross-compile from Apple Silicon.
- An inherited environment value that is not valid UTF-8 reaches the processes with its bad bytes replaced.
- Windows is not supported.
