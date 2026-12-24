#!/bin/sh
# Read-only process and system samples. No root privileges or browser needed.
set -eu
export LC_ALL=C
pid=${1:-}
seconds=${2:-120}
case "$pid" in ''|*[!0-9]*) echo "Usage: sh $0 PID [seconds]" >&2; exit 2;; esac
case "$seconds" in ''|*[!0-9]*) echo "Invalid duration" >&2; exit 2;; esac
proc=/proc/$pid
maps=$proc/smaps_rollup
if [ ! -r "$maps" ]; then maps=$proc/smaps; fi
if [ ! -r "$proc/stat" ] || [ ! -r "$maps" ]; then
    echo "Cannot read process $pid. Run as the process owner and check /proc access." >&2
    exit 1
fi
hz=$(getconf CLK_TCK)
set -- /proc/uptime "$proc/stat" "$proc/status" "$maps" /proc/meminfo
if [ -r /proc/pressure/memory ] && IFS= read -r _ < /proc/pressure/memory; then
    set -- "$@" /proc/pressure/memory
fi
{
    n=0
    while [ "$n" -le "$seconds" ] && [ -r "$proc/stat" ]; do
        # Count links in one pass. Some drivers expose native GPU sync
        # fences this way. Do not persist paths to the user's open files.
        counts=$(ls -ln "$proc/fd/" 2>/dev/null | awk '
            /^l/ { n++; if ($NF=="anon_inode:sync_file") fences++ }
            END { if (n) print n "," fences+0; else print "," }
        ')
        awk -v stat="$proc/stat" -v counts="$counts" '
            FILENAME == "/proc/uptime" { t=$1; next }
            FILENAME == stat {
                # The command name in parentheses can contain spaces.
                sub(/^[0-9]+ \(.*\) /,"")
                ticks=$12+$13; start=$20; next
            }
            /^(Rss|Pss|Anonymous|VmHWM|VmSwap|MemAvailable|SwapFree|CmaFree|CmaTotal):/ { f[$1]+=$2 }
            FILENAME == "/proc/pressure/memory" && $1=="some" {
                for (i=2;i<=NF;i++) if ($i ~ /^avg10=/) psi=substr($i,7)
            }
            END {
                if (f["Rss:"] > 0) {
                    extra=f["CmaTotal:"] "," f["CmaFree:"] "," psi "," counts
                    print t,ticks,start,f["Rss:"],f["Pss:"]+0,f["Anonymous:"]+0,f["VmHWM:"]+0,f["VmSwap:"]+0,f["MemAvailable:"]+0,f["SwapFree:"]+0,extra
                }
            }
        ' "$@" || break
        n=$((n+1))
        if [ "$n" -le "$seconds" ]; then sleep 1; fi
    done
} | awk -v hz="$hz" '
    BEGIN { print "seconds,cpu_one_core_pct,rss_kib,pss_kib,anonymous_kib,hwm_kib,process_swap_kib,system_available_kib,system_swap_free_kib,system_cma_total_kib,system_cma_free_kib,system_memory_some_avg10_pct,open_fds,sync_files" }
    NR==1 { base=$1; start=$3 }
    $3 != start { exit } # PID was reused.
    {
        cpu=(NR>1 && $1>last) ? sprintf("%.1f",100*($2-prev)/hz/($1-last)) : ""
        printf "%.2f,%s,%d,%d,%d,%d,%d,%d,%d,%s\n",$1-base,cpu,$4,$5,$6,$7,$8,$9,$10,$11
        last=$1; prev=$2; fflush()
    }
'
