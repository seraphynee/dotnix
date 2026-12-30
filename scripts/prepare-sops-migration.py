"""Produce a separate, encrypted candidate tree. Never install it."""

import argparse
import json
import os
import re
import subprocess
from pathlib import Path

import yaml


def decrypt(host):
    data = subprocess.check_output(
        ["sops", "decrypt", "--output-type", "json", f"secrets/{host}/secrets.yaml"],
        stderr=subprocess.DEVNULL,
    )
    return json.loads(data)


def split():
    shared = decrypt("shared")
    passwords = shared.pop("passwords")
    workstation = shared["keys"]["ssh"].pop("workstation")
    if set(workstation) != {"users"}:
        raise ValueError("Review shared workstation fields before migrating")
    users = workstation["users"]
    if set(passwords) != set(users) or set(users) != {
        "seraphynee",
        "micha",
        "chianyung",
    }:
        raise ValueError("Review shared accounts before migrating")
    yield "shared/secrets", shared
    for host, accounts in (
        ("acerus", ["seraphynee", "micha"]),
        ("esquire", ["seraphynee"]),
        ("mbp", ["chianyung"]),
    ):
        ssh = {"workstation": {"users": {name: users[name] for name in accounts}}}
        if host != "mbp":
            personal = decrypt(host)
            source = personal["keys"]["ssh"]
            machine = source.pop("workstation")
            if set(machine) != {"hosts"} or set(machine["hosts"]) != {host}:
                raise ValueError(f"Review workstation fields for {host}")
            ssh["workstation"].update(machine)
            ssh["github"] = {"auth": source["github"].pop("auth")}
            yield f"{host}/secrets", personal
        yield (
            f"{host}/system",
            {
                "keys": {"ssh": ssh},
                "passwords": {name: passwords[name] for name in accounts},
            },
        )
    yield "vps/secrets", decrypt("vps")


def prepare(output, recipients):
    if output.resolve().is_relative_to(Path.cwd()):
        raise ValueError("Choose a new directory outside this checkout")
    policy = yaml.safe_load(Path(".sops.yaml").read_text())
    old = {
        rule["path_regex"]: rule["key_groups"][0]["age"]
        for rule in policy["creation_rules"]
    }
    cny, spy = old[r"^secrets/shared/.*\.yaml$"]
    mbp = old[r"^secrets/mbp/.*\.yaml$"]
    if mbp[0] != cny or set(recipients) != {"acerus", "esquire", "vps", "recovery"}:
        raise ValueError("Check the existing policy and all four public recipients")
    keys = set(recipients.values())
    if not all(re.fullmatch("age1[a-z0-9]+", key) for key in keys):
        raise ValueError("Expected public native age recipients")
    if len(keys) != 4 or keys.intersection(policy["keys"]["users"] + [mbp[1]]):
        raise ValueError(
            "Machine and recovery recipients must be distinct from personal keys and each other"
        )
    access = {
        "shared/secrets": [cny, spy],
        "mbp/secrets": mbp,
        "mbp/system": mbp,
        "acerus/secrets": [spy],
        "esquire/secrets": [spy],
        "acerus/system": [recipients["acerus"]],
        "esquire/system": [recipients["esquire"]],
        "vps/secrets": [recipients["vps"]],
    }
    # Leave the unrelated, existing Mac file and its policy untouched.
    rules = [
        {
            "path_regex": "^" + re.escape(f"secrets/{name}.yaml") + "$",
            "age": ",".join(
                allowed if name == "mbp/secrets" else allowed + [recipients["recovery"]]
            ),
        }
        for name, allowed in access.items()
    ]
    output.mkdir(mode=0o700)
    (output / ".sops.yaml").write_text(yaml.safe_dump({"creation_rules": rules}))
    for name, data in split():
        filename = f"secrets/{name}.yaml"
        encrypted = subprocess.check_output(
            [
                "sops",
                "encrypt",
                "--filename-override",
                filename,
                "--input-type",
                "json",
                "--output-type",
                "yaml",
            ],
            cwd=output,
            input=json.dumps(data).encode(),
            stderr=subprocess.DEVNULL,
        )
        meta = yaml.safe_load(encrypted)["sops"]
        if {item["recipient"] for item in meta["age"]} != {
            *access[name],
            recipients["recovery"],
        }:
            raise ValueError(f"Unexpected recipients for {name}")
        dest = output / filename
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(encrypted)
    machines = {name: recipients[name] for name in ("acerus", "esquire", "vps")}
    (output / "secrets/machines.json").write_text(json.dumps(machines, indent=2) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "recipients",
        type=Path,
        help="JSON mapping acerus, esquire, vps and recovery to public age keys",
    )
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    os.umask(0o077)
    try:
        prepare(args.output, json.loads(args.recipients.read_text()))
    except subprocess.CalledProcessError:
        parser.error(
            "SOPS failed. Check source identities and public recipients. Discard any partial output."
        )
