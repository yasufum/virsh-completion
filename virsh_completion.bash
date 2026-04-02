# Bash completion for virsh
# Source this file or place it in /etc/bash_completion.d/virsh

_virsh_domains() {
    virsh list --all --name 2>/dev/null
}

_virsh_domains_running() {
    virsh list --name 2>/dev/null
}

_virsh_domains_shutoff() {
    virsh list --inactive --name 2>/dev/null
}

_virsh_networks() {
    virsh net-list --all --name 2>/dev/null
}

_virsh_pools() {
    virsh pool-list --all --name 2>/dev/null
}

_virsh_volumes() {
    local pool="$1"
    if [[ -n "$pool" ]]; then
        virsh vol-list "$pool" 2>/dev/null | awk 'NR>2 && NF {print $1}'
    fi
}

_virsh_snapshots() {
    local domain="$1"
    if [[ -n "$domain" ]]; then
        virsh snapshot-list "$domain" 2>/dev/null | awk 'NR>2 && NF {print $1}'
    fi
}

_virsh_checkpoints() {
    local domain="$1"
    if [[ -n "$domain" ]]; then
        virsh checkpoint-list "$domain" 2>/dev/null | awk 'NR>2 && NF {print $1}'
    fi
}

_virsh_interfaces() {
    virsh iface-list --all 2>/dev/null | awk 'NR>2 && NF {print $1}'
}

_virsh_nwfilters() {
    virsh nwfilter-list 2>/dev/null | awk 'NR>2 && NF {print $2}'
}

_virsh_secrets() {
    virsh secret-list 2>/dev/null | awk 'NR>2 && NF {print $1}'
}

_virsh_nodedevs() {
    virsh nodedev-list 2>/dev/null
}

_virsh() {
    local cur prev words cword
    _init_completion || return

    local all_commands=(
        # Domain Management
        attach-device attach-disk attach-interface autostart
        blkdeviotune blkiotune blockcommit blockcopy blockjob blockpull blockresize
        change-media console cpu-stats create define desc destroy
        detach-device detach-device-alias detach-disk detach-interface
        domdisplay domfsfreeze domfsthaw domfsinfo domfstrim
        domhostname domid domif-setlink domiftune
        domjobabort domjobinfo domlaunchsecinfo domsetlaunchsecstate
        domname domrename dompmsuspend dompmwakeup domuuid
        domxml-from-native domxml-to-native
        dump dumpxml edit
        get-user-sshkeys inject-nmi
        iothreadadd iothreaddel iothreadinfo iothreadpin iothreadset
        managedsave managedsave-dumpxml managedsave-edit managedsave-remove managedsave-define
        memtune migrate migrate-compcache migrate-setmaxdowntime
        migrate-getmaxdowntime migrate-setspeed migrate-getspeed
        numatune perf
        reboot reset restore resume save save-image-define save-image-dumpxml save-image-edit
        schedinfo send-key send-process-signal setmaxmem setmem setvcpus shutdown
        start suspend ttyconsole undefine update-device
        vcpucount vcpuinfo vcpupin emulatorpin
        vncdisplay guestinfo domdirtyrate-calc dom-fd-associate
        setvcpu domblkthreshold
        # Domain Monitoring
        domblkerror domblkinfo domblklist domblkstat domcontrol
        domif-getlink domifaddr domiflist domifstat
        dominfo dommemstat domstate domstats domtime list
        # Domain Events
        event
        # Host and Hypervisor
        allocpages capabilities cpu-baseline cpu-compare cpu-models
        domcapabilities freecell freepages hostname
        hypervisor-cpu-baseline hypervisor-cpu-compare
        maxvcpus node-memory-tune nodecpumap nodecpustats nodeinfo nodememstats
        nodesevinfo nodesuspend sysinfo uri version
        # Checkpoint
        checkpoint-create checkpoint-create-as checkpoint-delete checkpoint-dumpxml
        checkpoint-edit checkpoint-info checkpoint-list checkpoint-parent
        # Interface
        iface-begin iface-bridge iface-commit iface-define iface-destroy iface-dumpxml
        iface-edit iface-list iface-mac iface-name iface-rollback iface-start
        iface-unbridge iface-undefine
        # Network Filter
        nwfilter-define nwfilter-dumpxml nwfilter-edit nwfilter-list nwfilter-undefine
        nwfilter-binding-create nwfilter-binding-delete nwfilter-binding-dumpxml
        nwfilter-binding-list
        # Networking
        net-autostart net-create net-define net-desc net-destroy net-dhcp-leases
        net-dumpxml net-edit net-event net-info net-list net-metadata
        net-name net-start net-undefine net-update net-uuid
        net-port-list net-port-create net-port-dumpxml net-port-delete
        # Node Device
        nodedev-create nodedev-destroy nodedev-detach nodedev-dumpxml nodedev-list
        nodedev-reattach nodedev-reset nodedev-event nodedev-define nodedev-undefine
        nodedev-start nodedev-autostart nodedev-info
        # Secret
        secret-define secret-dumpxml secret-event secret-get-value
        secret-list secret-set-value secret-undefine
        # Snapshot
        snapshot-create snapshot-create-as snapshot-current snapshot-delete
        snapshot-dumpxml snapshot-edit snapshot-info snapshot-list
        snapshot-parent snapshot-revert
        # Backup
        backup-begin backup-dumpxml
        # Storage Pool
        find-storage-pool-sources-as find-storage-pool-sources
        pool-autostart pool-build pool-create-as pool-create
        pool-define-as pool-define pool-delete pool-destroy pool-dumpxml
        pool-edit pool-info pool-list pool-name pool-refresh
        pool-start pool-undefine pool-uuid pool-event pool-capabilities
        # Storage Volume
        vol-clone vol-create-as vol-create vol-create-from vol-delete
        vol-download vol-dumpxml vol-info vol-key vol-list
        vol-name vol-path vol-pool vol-resize vol-upload vol-wipe
        # Virsh itself
        cd echo exit help pwd quit connect
    )

    # Global virsh options (before the subcommand)
    local global_opts=(
        -c --connect
        -d --debug
        -e --escape
        -h --help
        -k --keepalive-interval
        -K --keepalive-count
        -l --log
        -q --quiet
        -r --readonly
        -t --timing
        -v --version
        --version
    )

    # Find the subcommand position (first non-option argument)
    local subcmd=""
    local subcmd_idx=0
    local i
    for (( i=1; i < ${#words[@]}-1; i++ )); do
        if [[ "${words[i]}" != -* ]]; then
            subcmd="${words[i]}"
            subcmd_idx=$i
            break
        fi
    done

    # Complete global options or subcommand
    if [[ -z "$subcmd" ]]; then
        if [[ "$cur" == -* ]]; then
            COMPREPLY=( $(compgen -W "${global_opts[*]}" -- "$cur") )
        else
            COMPREPLY=( $(compgen -W "${all_commands[*]}" -- "$cur") )
        fi
        return
    fi

    # Per-subcommand completion
    case "$subcmd" in

        # --- Commands that take a running or all domain ---
        console|destroy|domblkerror|domblkinfo|domblklist|domblkstat|\
        domcontrol|domif-getlink|domifaddr|domiflist|domifstat|\
        dominfo|dommemstat|domstate|domstats|domtime|\
        domhostname|domuuid|domid|domname|\
        domjobabort|domjobinfo|domlaunchsecinfo|\
        domdisplay|domfsfreeze|domfsthaw|domfsinfo|domfstrim|\
        cpu-stats|inject-nmi|reboot|reset|resume|send-key|\
        send-process-signal|shutdown|start|suspend|\
        dompmsuspend|dompmwakeup|domrename|ttyconsole|\
        vncdisplay|guestinfo|domblkthreshold|\
        iothreadinfo|iothreadpin|iothreadset|iothreaddel|iothreadadd|\
        vcpucount|vcpuinfo|vcpupin|emulatorpin|\
        perf|schedinfo|setmaxmem|setmem|setvcpus|setvcpu|\
        blkdeviotune|blkiotune|blockjob|blockpull|blockresize|blockcommit|blockcopy|\
        change-media|desc|domif-setlink|domiftune|\
        get-user-sshkeys|guestinfo|numatune|memtune|\
        dumpxml|edit|update-device|attach-device|detach-device|detach-device-alias|\
        attach-disk|detach-disk|attach-interface|detach-interface|\
        dump|save|managedsave|managedsave-remove|\
        migrate|migrate-compcache|migrate-setmaxdowntime|\
        migrate-getmaxdowntime|migrate-setspeed|migrate-getspeed|\
        domdirtyrate-calc|dom-fd-associate|\
        backup-begin|backup-dumpxml)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_domains)" -- "$cur") )
            fi
            ;;

        autostart)
            case "$cur" in
                --*)
                    COMPREPLY=( $(compgen -W "--disable" -- "$cur") ) ;;
                *)
                    if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                        COMPREPLY=( $(compgen -W "$(_virsh_domains)" -- "$cur") )
                    fi ;;
            esac
            ;;

        undefine)
            case "$cur" in
                --*)
                    COMPREPLY=( $(compgen -W "
                        --managed-save --snapshots-metadata --checkpoints-metadata
                        --wipe-storage --remove-all-storage --delete-snapshots
                        --nvram --keep-nvram --tpm
                    " -- "$cur") ) ;;
                *)
                    if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                        COMPREPLY=( $(compgen -W "$(_virsh_domains)" -- "$cur") )
                    fi ;;
            esac
            ;;

        list)
            COMPREPLY=( $(compgen -W "
                --inactive --all --transient --persistent
                --with-snapshot --without-snapshot
                --state-running --state-paused --state-shutoff --state-other
                --autostart --no-autostart
                --with-managed-save --without-managed-save
                --uuid --name --id --table --managed-save --title
            " -- "$cur") )
            ;;

        define|create)
            # Complete XML files
            COMPREPLY=( $(compgen -f -X '!*.xml' -- "$cur")
                        $(compgen -d -- "$cur") )
            ;;

        restore|save-image-define|save-image-dumpxml|save-image-edit)
            # Complete save files
            COMPREPLY=( $(compgen -f -- "$cur") )
            ;;

        managedsave-dumpxml|managedsave-edit|managedsave-define)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_domains)" -- "$cur") )
            fi
            ;;

        # --- Snapshot commands ---
        snapshot-create|snapshot-dumpxml|snapshot-info|\
        snapshot-list|snapshot-parent|snapshot-current)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_domains)" -- "$cur") )
            fi
            ;;

        snapshot-delete|snapshot-edit|snapshot-revert)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_domains)" -- "$cur") )
            elif [[ $cword -eq $((subcmd_idx+2)) ]]; then
                local domain="${words[subcmd_idx+1]}"
                COMPREPLY=( $(compgen -W "$(_virsh_snapshots "$domain")" -- "$cur") )
            fi
            ;;

        snapshot-create-as)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_domains)" -- "$cur") )
            else
                COMPREPLY=( $(compgen -W "
                    --name --description --print-xml --no-metadata
                    --halt --disk-only --reuse-external --quiesce --atomic
                    --live --memspec --diskspec
                " -- "$cur") )
            fi
            ;;

        # --- Checkpoint commands ---
        checkpoint-create|checkpoint-dumpxml|checkpoint-info|\
        checkpoint-list|checkpoint-parent)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_domains)" -- "$cur") )
            fi
            ;;

        checkpoint-delete|checkpoint-edit)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_domains)" -- "$cur") )
            elif [[ $cword -eq $((subcmd_idx+2)) ]]; then
                local domain="${words[subcmd_idx+1]}"
                COMPREPLY=( $(compgen -W "$(_virsh_checkpoints "$domain")" -- "$cur") )
            fi
            ;;

        checkpoint-create-as)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_domains)" -- "$cur") )
            else
                COMPREPLY=( $(compgen -W "
                    --name --description --print-xml --quiesce --diskspec
                " -- "$cur") )
            fi
            ;;

        # --- Network commands ---
        net-autostart|net-destroy|net-dumpxml|net-edit|net-info|\
        net-name|net-start|net-undefine|net-uuid|net-desc|\
        net-dhcp-leases|net-metadata|net-update|net-event|\
        net-port-list|net-port-create|net-port-dumpxml|net-port-delete)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_networks)" -- "$cur") )
            fi
            ;;

        net-list)
            COMPREPLY=( $(compgen -W "
                --inactive --all --persistent --transient
                --autostart --no-autostart --uuid --name --table
            " -- "$cur") )
            ;;

        net-create|net-define)
            COMPREPLY=( $(compgen -f -X '!*.xml' -- "$cur")
                        $(compgen -d -- "$cur") )
            ;;

        # --- Storage pool commands ---
        pool-autostart|pool-build|pool-destroy|pool-dumpxml|pool-edit|\
        pool-info|pool-name|pool-refresh|pool-start|pool-undefine|\
        pool-uuid|pool-delete|pool-event)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_pools)" -- "$cur") )
            fi
            ;;

        pool-list)
            COMPREPLY=( $(compgen -W "
                --inactive --all --transient --persistent
                --autostart --no-autostart --uuid --name --table --details
            " -- "$cur") )
            ;;

        pool-create|pool-define)
            COMPREPLY=( $(compgen -f -X '!*.xml' -- "$cur")
                        $(compgen -d -- "$cur") )
            ;;

        pool-create-as|pool-define-as)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                : # pool name — free text
            elif [[ $cword -eq $((subcmd_idx+2)) ]]; then
                COMPREPLY=( $(compgen -W "
                    dir fs netfs logical disk iscsi iscsi-direct scsi mpath
                    rbd sheepdog gluster zfs vstorage
                " -- "$cur") )
            else
                COMPREPLY=( $(compgen -W "
                    --print-xml --source-host --source-path --source-dev
                    --source-name --target --source-format --auth-type
                    --auth-username --secret-usage --secret-uuid --adapter-name
                    --adapter-wwnn --adapter-wwpn --adapter-parent
                    --build --no-overwrite --overwrite
                " -- "$cur") )
            fi
            ;;

        # --- Storage volume commands ---
        vol-clone|vol-delete|vol-download|vol-dumpxml|vol-info|\
        vol-key|vol-name|vol-path|vol-pool|vol-resize|\
        vol-upload|vol-wipe|vol-create-from)
            case "$prev" in
                --pool|-p)
                    COMPREPLY=( $(compgen -W "$(_virsh_pools)" -- "$cur") ) ;;
                *)
                    if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                        : # volume name/path — could be free text or completed per pool
                    fi ;;
            esac
            ;;

        vol-list)
            case "$cur" in
                --*)
                    COMPREPLY=( $(compgen -W "--details --uuid --name" -- "$cur") ) ;;
                *)
                    COMPREPLY=( $(compgen -W "$(_virsh_pools)" -- "$cur") ) ;;
            esac
            ;;

        vol-create)
            COMPREPLY=( $(compgen -f -X '!*.xml' -- "$cur")
                        $(compgen -d -- "$cur") )
            ;;

        vol-create-as)
            case "$cur" in
                --*)
                    COMPREPLY=( $(compgen -W "
                        --capacity --allocation --format --backing-vol
                        --backing-vol-format --prealloc-metadata --print-xml
                    " -- "$cur") ) ;;
                *)
                    if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                        COMPREPLY=( $(compgen -W "$(_virsh_pools)" -- "$cur") )
                    fi ;;
            esac
            ;;

        # --- Interface commands ---
        iface-destroy|iface-dumpxml|iface-edit|iface-mac|iface-start|\
        iface-unbridge|iface-undefine)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_interfaces)" -- "$cur") )
            fi
            ;;

        iface-list)
            COMPREPLY=( $(compgen -W "--inactive --all" -- "$cur") )
            ;;

        iface-define)
            COMPREPLY=( $(compgen -f -X '!*.xml' -- "$cur")
                        $(compgen -d -- "$cur") )
            ;;

        iface-name)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                : # MAC address — free text
            fi
            ;;

        iface-bridge)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_interfaces)" -- "$cur") )
            else
                COMPREPLY=( $(compgen -W "--no-stp --delay --no-start" -- "$cur") )
            fi
            ;;

        # --- Network filter commands ---
        nwfilter-dumpxml|nwfilter-edit|nwfilter-undefine)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_nwfilters)" -- "$cur") )
            fi
            ;;

        nwfilter-define|nwfilter-binding-create)
            COMPREPLY=( $(compgen -f -X '!*.xml' -- "$cur")
                        $(compgen -d -- "$cur") )
            ;;

        # --- Secret commands ---
        secret-dumpxml|secret-get-value|secret-set-value|secret-undefine|secret-event)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_secrets)" -- "$cur") )
            fi
            ;;

        secret-define)
            COMPREPLY=( $(compgen -f -X '!*.xml' -- "$cur")
                        $(compgen -d -- "$cur") )
            ;;

        # --- Node device commands ---
        nodedev-destroy|nodedev-detach|nodedev-dumpxml|nodedev-reattach|\
        nodedev-reset|nodedev-undefine|nodedev-start|nodedev-autostart|nodedev-info)
            if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                COMPREPLY=( $(compgen -W "$(_virsh_nodedevs)" -- "$cur") )
            fi
            ;;

        nodedev-list)
            COMPREPLY=( $(compgen -W "
                --tree --cap --inactive --all
            " -- "$cur") )
            ;;

        nodedev-create|nodedev-define)
            COMPREPLY=( $(compgen -f -X '!*.xml' -- "$cur")
                        $(compgen -d -- "$cur") )
            ;;

        # --- Host/hypervisor commands ---
        cpu-compare|hypervisor-cpu-compare)
            COMPREPLY=( $(compgen -f -X '!*.xml' -- "$cur")
                        $(compgen -d -- "$cur") )
            ;;

        cpu-baseline|hypervisor-cpu-baseline)
            COMPREPLY=( $(compgen -f -X '!*.xml' -- "$cur")
                        $(compgen -d -- "$cur") )
            ;;

        cpu-models)
            : # architecture — free text (e.g. x86_64)
            ;;

        connect)
            COMPREPLY=( $(compgen -W "
                qemu:///system qemu:///session
                qemu+ssh:// qemu+tcp:// qemu+tls://
                xen:/// lxc:/// vz:///
            " -- "$cur") )
            ;;

        help)
            COMPREPLY=( $(compgen -W "${all_commands[*]}
                domain monitor events host checkpoint interface filter
                network nodedev secret snapshot backup pool volume virsh
            " -- "$cur") )
            ;;

        version)
            COMPREPLY=( $(compgen -W "--daemon" -- "$cur") )
            ;;

        migrate)
            case "$cur" in
                --*)
                    COMPREPLY=( $(compgen -W "
                        --live --offline --direct --p2p --tunnelled
                        --persistent --undefinesource --suspend --copy-storage-all
                        --copy-storage-inc --change-protection --unsafe --verbose
                        --abort-on-error --domain --desturi --migrateuri --graphicsuri
                        --listen-address --dname --timeout --timeout-suspend
                        --compressed --auto-converge --postcopy --postcopy-after-precopy
                        --parallel --parallel-connections --tls --xml --bandwidth
                    " -- "$cur") ) ;;
                *)
                    if [[ $cword -eq $((subcmd_idx+1)) ]]; then
                        COMPREPLY=( $(compgen -W "$(_virsh_domains)" -- "$cur") )
                    fi ;;
            esac
            ;;

    esac

    # Append a space after completion unless it ends with /
    [[ ${#COMPREPLY[@]} -eq 1 && "${COMPREPLY[0]}" != */ ]] && \
        COMPREPLY[0]="${COMPREPLY[0]}"
}

complete -F _virsh virsh
