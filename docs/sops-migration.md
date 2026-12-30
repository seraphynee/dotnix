# Separate machine and personal age identities

Existing profiles keep using their current encrypted files until
`secrets/machines.json` is present. Bootstrap refuses to transfer a key
until the migration is complete. Never add the manifest on its own.

## Prepare a candidate

1. On a trusted system, create independent native age identities for
   `acerus`, `esquire`, and `vps`. Create the recovery identity offline.
   Use `age-keygen -o /secure/path` with private storage outside this repo.
   Keep each private key separate. Use `age-keygen -y /secure/path` to
   collect only public recipients into a JSON object keyed by those three
   names and `recovery`.
2. From the checkout, set `SOPS_AGE_KEY_FILE` to the existing identity that
   can read the current shared, workstation and VPS files. Run the following
   with a **new** output directory outside the checkout.

   ```sh
   nix run .#prepare-sops-migration -- /secure/recipients.json /secure/candidate
   ```

   The tool decrypts in memory and re-encrypts with fresh SOPS data keys.
   It writes a candidate policy, public machine manifest and encrypted files.
   Discard incomplete output on failure. The old files stay in place.

## Verify before switching

From the candidate directory, test each file with each expected key in
isolation. Use a clean temporary home and the absolute path to one key.
Repeat the recovery checks on the offline machine.

```sh
env -i PATH="$PATH" HOME="$(mktemp -d)" SOPS_AGE_KEY_FILE="$key" \
  sops decrypt --output /dev/null secrets/acerus/system.yaml
```

| Candidate file under `secrets/` | Recipients in addition to recovery |
| --- | --- |
| `acerus/system.yaml`, `esquire/system.yaml` | Respective machine only |
| `vps/secrets.yaml` | VPS only |
| `acerus/secrets.yaml`, `esquire/secrets.yaml` | Personal `spy` |
| `shared/secrets.yaml` | Personal `spy` and `cny` |
| `mbp/system.yaml` | Existing `cny` and `mbp` |

Verify that cross-machine decryption fails. Check the application settings,
account hashes and SSH keys before approving the split. The new Mac system
file holds the Mac account data removed from shared secrets. The existing
`mbp/secrets.yaml` keeps its current recipients and stays in the checkout.
The candidate removes `mca` from the laptop file. Confirm that access can
end before adopting it.

## Roll out together

Keep a secure rollback copy of the original identities and configuration.
Provision each NixOS system's own key at `/var/lib/sops-nix/keys.txt`
as root with mode 0600, including the persistent backing path where used.
Keep personal keys in Home Manager's separate key file. Confirm console
access before changing credentials. Merge all candidate files into the
checkout together, preserving `mbp/secrets.yaml`. Track the new encrypted
files and public manifest, then run `nix flake check` before switching.
Verify logins, Home Manager and recovery before retiring old identities.

Re-encryption does not revoke historical secrets. Rotate any previously
exposed passwords, SSH keys and tokens at their sources. Use distinct
passwords for the two workstations if a shared password is no longer wanted.
