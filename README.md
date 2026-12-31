# dotnix

## Background

Managing personal infrastructure across multiple machines is painful when everything is done manually. This repository exists to make workstation and system setup reproducible, versioned, and fast to recover.

The main problems this repo solves:

- **Reinstall anxiety**: a fresh machine should be bootstrapped quickly, not rebuilt from memory.
- **Configuration drift**: laptop and desktop environments should stay consistent over time.
- **Cross-platform complexity**: NixOS and macOS should share one source of truth where possible.
- **Operational reliability**: installation, rebuild, formatting, and checks should be automated through repeatable commands.
- **Security hygiene**: sensitive values should stay encrypted and managed declaratively.

In short, this repo is needed so infrastructure changes are intentional, auditable, and easy to reproduce.

## Features

- **Single flake, multiple hosts**: manages multiple host targets from one codebase (Linux and Darwin).
- **Declarative system provisioning**: uses Disko-driven layouts, including Btrfs/LUKS-based host setups.
- **Bootstrap-ready install flow**: includes the read-only `bootstrap-preflight` and confirmed `bootstrap` recipes for physical NixOS machines.
- **Modular architecture**: split into reusable modules for hosts, users, system settings, shell tooling, and services.
- **Secrets management with SOPS**: encrypted per-host and shared secrets are tracked safely in-repo.
- **Daily workflow automation**: quality and maintenance commands are centralized (`fmt`, `check`, updates, hooks).
- **Security and CI checks**: GitHub workflows cover linting, flake checks, lockfile updates, and secret scanning.
- **Remote install support**: documented bootstrap SSH flow is available in `docs/nixos-installer-bootstrap-ssh.md`.
- **SSH bookmarks**: declarative host metadata and 1Password agent scoping are documented in `docs/ssh-bookmarks.md`.

## Repository Layout

```text
.
├── nix/          # Flake composition, inputs, tooling, formatting, and checks
├── modules/      # Den aspects: technical category → subcategory → feature
├── lib/          # Focused implementations shared behind module facades
├── data/         # Non-secret declarative host and repository metadata
├── dots/         # Native application and shell configuration
├── scripts/      # Reusable operational and packaged scripts
├── secrets/      # Encrypted sops-nix payloads
├── docs/         # Durable operator documentation, designs, and plans
├── macos/        # Manually managed non-XDG macOS application data
└── templates/    # Retained project templates
```

`flake.nix` is generated from the flake-file declarations under `nix/`; edit
those declarations and run `write-flake` (inside the `devenv` shell) instead of
editing `flake.nix` directly.

## Flake Input Policy

Prefer packages from the pinned `nixpkgs` when they provide the needed version
and integration. Keep a dedicated input when it is newer, supplies a required
NixOS/Home Manager module, is unavailable in `nixpkgs`, provides pinned source
content, or belongs to the Den/flake framework. Recompare package versions when
updating the lock file; an input should not remain merely because it existed
before.

## Following a Den configuration

Start in `modules/hosts/` for a machine or `modules/users/` for a person.
For example, Acerus uses `mkWorkstation` from `modules/lib.nix` to create
both `acerus` (Lanzaboote) and `acerus-installer` (systemd-boot). They share
the same disk, user, workstation profile and hardware configuration.

- `modules/profiles/` groups capabilities selected by machines.
- `modules/features/` groups capabilities selected by people. For example,
  the development feature includes `<shell/tmux>`.
- `modules/defaults.nix` sets the shared defaults and both directions of
  host and user sharing. A user's NixOS or Darwin settings can affect the
  entire machine. A host's Home Manager settings reach its users.
- Standalone homes have no machine profile. The standalone `seraphynee`
  home uses shared SOPS declarations and its own unfree-enabled package set.

Use [direct nesting](https://den.denful.dev/guides/configure-aspects/)
for selectable aspects. For example, define `den.aspects.shell.tmux` and
select it with `<shell/tmux>` in an `includes` list. Selecting the parent
does not automatically enable its children. Reserve `provides` for explicit
delivery to another entity. Avoid selecting all children of a namespace
that contains alternatives such as bootloaders.

## Where New Configuration Belongs

- Add an atomic Den aspect to the matching technical category under `modules/`.
  Use subcategories for substantial groups: `shell/shells/`, `shell/ai/`,
  `shell/multiplexer/`, `apps/browsers/`, or `system/boot/`.
  Keep its public aspect path independently selectable; physical paths are not
  public Den names. For example, `modules/shell/multiplexer/tmux.nix` still
  declares `<shell/tmux>` and consumes `dots/config/tmux/`.
- Keep cohesive small categories together, such as `shell/vcs.nix` and
  `shell/file-navigation.nix`. Use descriptive kebab-case filenames, with at
  most two directory levels below a technical category. Review files above
  200 lines by responsibility; do not split merely to meet a line limit.
- Put a large focused implementation under `lib/` only when keeping it inside
  its category module would make that module difficult to scan.
- Put native application files under `dots/config/<application>/`, then add an
  explicit module reference. Presence under `dots/` alone does not deploy a
  file. Consult the [native configuration inventory](dots/README.md) for each
  subtree's wiring and dormant exceptions. Preserve explicit file deployment
  lists instead of automatically deploying entire directories. Use
  `xdg.configFile = xdgSources [ "tmux/tmux.conf" ];` when the destination
  matches the path under `dots/config/`. Bind `xdgSources` in the outer module.
- Use the `paths` argument declared in `nix/den.nix` for repository assets:
  `paths.dots + "/config/tmux/tmux.conf"`, `paths.scripts`, and `paths.secrets`.
  Capture it in the outer flake module and pass it explicitly to imported
  helpers; nested Home Manager modules do not inherit flake arguments.
- Put client-specific AI generators in `lib/shell/ai/` and reusable SOPS
  builders in `lib/secrets/sops/`. Host-specific SOPS declarations live in
  `modules/secrets/sops/<host>.nix` under their existing provider names.
- Keep core flake wiring in `nix/dendritic.nix` and grouped input declarations
  in `nix/inputs/`. Preserve input-specific `follows` and lockfile pins.
- Put flake evaluation checks under `nix/checks/`.
- Put reusable operational commands under `scripts/` and expose them through a
  module, `devenv.nix` scripts, or operator documentation.
- Put secrets under `secrets/` only as encrypted SOPS payloads and declare them
  through sops-nix.
- Put durable Superpowers designs and plans under `docs/superpowers/`. Local
  execution reports, diffs, snapshots, and progress state belong under the
  ignored `.superpowers/sdd/` path.

## Retained but Unwired Assets

Some configuration is intentionally retained without automatic deployment:

- `macos/` contains manually managed application data outside the XDG layout.
- `templates/empty/` is not currently exposed as a flake template output.
- Atuin, Sesh, Swaylock, XDG portal, and Niri files under `dots/config/` are
  dormant or superseded by inline configuration. Check for an explicit source
  reference in `modules/` before treating any native file as active.

## Development Environment

Devenv and Direnv provide the primary repository environment, commands, and Git
hooks. Run `direnv allow` after cloning to activate the environment in-place,
or enter manually with `devenv shell`. Run `devenv info` to list available
scripts. The flake-native `nix develop` shell remains available as a separate
fallback; the two entry points are intentionally retained rather than
consolidated by the repository-curation refactor.

## Physical Bootstrap Workflow

The physical-machine SSH workflow is documented in
[`docs/nixos-installer-bootstrap-ssh.md`](docs/nixos-installer-bootstrap-ssh.md).
Complete the [SOPS migration](docs/sops-migration.md) first. Set `machine_key`
to the path of the dedicated machine identity and `fingerprint` from the live installer console as described there.
Run a read-only check first, then run the install recipe only after reviewing
the stable `/dev/disk/by-id/` target and its `ERASE` confirmation:

```bash
bootstrap-preflight acerus root@TARGET \
  --host-fingerprint "$fingerprint" \
  --age-identity "$machine_key"
bootstrap acerus root@TARGET \
  --host-fingerprint "$fingerprint" \
  --age-identity "$machine_key"
```

The recipes support password, existing-key, and bootstrap-key SSH modes. They
are for physical `acerus`, `esquire`, and similarly declared hosts; the
installer profile is selected automatically (`acerus-installer` or
`esquire-installer`). After the first healthy boot, the operator manually
switches to the daily profile and completes the Secure Boot transition.

The `vps` host remains a separate server profile and is not a target for this
disk-inspection or disk-erasing workflow.
