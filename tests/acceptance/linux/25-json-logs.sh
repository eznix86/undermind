#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: echo to-out; echo to-err >&2; exec sleep 100' -- --log json
wait_log '"message":"to-out"'
wait_log '"message":"to-err"'

assert_record() {
  grep -F "\"message\":\"$3\"" "$1" | perl -MJSON::PP -e '
    my $record = decode_json(scalar <STDIN>);
    $record->{time} =~ /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z\z/ or die "time $record->{time}\n";
    $record->{process} eq "web" or die "process $record->{process}\n";
    $record->{instance} == 1 or die "instance\n";
    $record->{stream} eq $ARGV[0] or die "stream $record->{stream}\n";
    $record->{message} eq $ARGV[1] or die "message $record->{message}\n"' "$2" "$3" || fail "bad $2 record in $1"
}

logs
assert_record "$WORK/out" stdout to-out
assert_record "$WORK/err" stderr to-err
