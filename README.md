# virsh-completion

Bash and Zsh completion scripts for the `virsh` command (libvirt).

## Features

- **Subcommand completion** — all virsh subcommands across every category (domain, network, storage, snapshot, checkpoint, interface, filter, secret, node device, host)
- **Global option completion** — flags like `--connect`, `--debug`, `--readonly`, etc.
- **Dynamic domain completion** — domain names fetched live from `virsh list --all`
- **Dynamic network completion** — network names from `virsh net-list --all`
- **Dynamic storage pool completion** — pool names from `virsh pool-list --all`
- **Dynamic interface completion** — host interface names from `virsh iface-list --all`
- **Dynamic network filter completion** — filter names from `virsh nwfilter-list`
- **Dynamic secret completion** — secret UUIDs from `virsh secret-list`
- **Dynamic node device completion** — device names from `virsh nodedev-list`
- **Snapshot-aware completion** — `snapshot-delete`, `snapshot-edit`, `snapshot-revert` complete snapshot names scoped to the specified domain
- **Checkpoint-aware completion** — `checkpoint-delete`, `checkpoint-edit` complete checkpoint names scoped to the specified domain
- **XML file completion** — commands that accept XML files (e.g. `define`, `net-create`, `pool-define`) complete `.xml` files
- **Subcommand-specific flags** — common flags for `list`, `net-list`, `pool-list`, `undefine`, `migrate`, `autostart`, `pool-create-as`, etc.
- **`connect` URI suggestions** — common hypervisor URIs (`qemu:///system`, `qemu+ssh://`, `xen:///`, etc.)

## Files

| File | Shell |
|---|---|
| `virsh_completion.bash` | Bash |
| `_virsh` | Zsh |

## Installation

### Bash — per-user (recommended)

1. Copy the script to your home directory:

   ```bash
   cp virsh_completion.bash ~/.virsh_completion.bash
   ```

2. Add the following line to your `~/.bashrc`:

   ```bash
   source ~/.virsh_completion.bash
   ```

3. Reload your shell:

   ```bash
   source ~/.bashrc
   ```

### Bash — system-wide

Copy the script to the bash completion directory so it is loaded automatically for all users:

```bash
sudo cp virsh_completion.bash /etc/bash_completion.d/virsh
```

No further configuration is needed. The completion will be active in new shell sessions.

### Bash — one-shot (current session only)

```bash
source /path/to/virsh_completion.bash
```

### Zsh — per-user (recommended)

1. Create a directory for custom completions and copy the file there:

   ```zsh
   mkdir -p ~/.zsh/completions
   cp _virsh ~/.zsh/completions/_virsh
   ```

2. Add the directory to your `$fpath` and enable completions in `~/.zshrc`.
   The `fpath` assignment must come **before** `compinit`:

   ```zsh
   fpath=(~/.zsh/completions $fpath)
   autoload -Uz compinit && compinit
   ```

3. Reload your shell:

   ```zsh
   source ~/.zshrc
   ```

   Or rebuild the completion cache immediately:

   ```zsh
   rm -f ~/.zcompdump && compinit
   ```

### Zsh — system-wide

Copy the file to a directory already on the global `$fpath`, such as the site-functions directory:

```zsh
sudo cp _virsh /usr/local/share/zsh/site-functions/_virsh
```

The completion will be active for all users in new shell sessions.

### Zsh — oh-my-zsh

Place the file in the custom completions directory:

```zsh
cp _virsh ~/.oh-my-zsh/completions/_virsh
```

Then reload:

```zsh
exec zsh
```

## Requirements

- **virsh** in `PATH`
- The user running the shell must have permission to query libvirt (either as root or a member of the `libvirt` group)
- **Bash**: `bash-completion` package installed (`_init_completion` must be available)
- **Zsh**: `compinit` loaded (standard in any modern Zsh setup)

## Usage

After installation, press `Tab` to trigger completion:

```
virsh <Tab>                     # list all subcommands
virsh --<Tab>                   # list global options
virsh start <Tab>               # complete domain names
virsh net-start <Tab>           # complete network names
virsh pool-start <Tab>          # complete pool names
virsh vol-list <Tab>            # complete pool names
virsh snapshot-revert dom <Tab> # complete snapshot names for 'dom'
virsh checkpoint-delete dom <Tab> # complete checkpoint names for 'dom'
virsh define <Tab>              # complete .xml files
virsh list --<Tab>              # complete list-specific flags
virsh connect <Tab>             # suggest common hypervisor URIs
```
