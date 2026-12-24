# Playground

`mock` is one fake program with several tools. Run `./mock` to list them.

```sh
cd examples/playground
alias undermind="$PWD/../../dist/undermind-macos-arm64"
```

## A healthy app

```sh
undermind start --before migrate --scale web=2 --cron "cleanup=* * * * *"
```

In a second terminal, in the same folder and with the same alias:

```sh
undermind status
curl localhost:3000
undermind run cleanup
undermind restart web.2
```

Press Ctrl+C in the first terminal to stop.

## Trouble

Stop the healthy app first. Then run each line and look at the exit code with `echo $?`.

| Command | What you see |
|---|---|
| `undermind start -f Procfile.trouble --only worker,crash` | `crash` exits 3, everything stops, exit 3 |
| `undermind start -f Procfile.trouble --only worker,crash --can-die crash` | `worker` carries on |
| `undermind start -f Procfile.trouble --only slow` | Ctrl+C waits 3 seconds, exit 0 |
| `undermind start -f Procfile.trouble --only stubborn --grace 2` | Ctrl+C kills it after 2 seconds, exit 137 |
| `undermind start -f Procfile.trouble --only spam,vars --can-die spam,vars` | 1000 whole lines and the variables, exit 0 |
