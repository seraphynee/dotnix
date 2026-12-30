"""Exercise the migration with disposable identities and no operator keys."""

import json
import os
import subprocess
from pathlib import Path

import yaml

root = Path.cwd()
source = root / "source"
candidate = root / "candidate"
source.mkdir()
os.chdir(source)
public = {}
for name in ("spy", "cny", "mca", "mbp", "acerus", "esquire", "vps", "recovery"):
    secret = root / name
    subprocess.run(["age-keygen", "-o", secret], check=True, stderr=subprocess.DEVNULL)
    public[name] = subprocess.check_output(
        ["age-keygen", "-y", secret], text=True
    ).strip()

policy = {
    "keys": {"users": [public[name] for name in ("spy", "cny", "mca")]},
    "creation_rules": [
        {
            "path_regex": rf"^secrets/{host}/.*\.yaml$",
            "key_groups": [{"age": [public["cny"], public[other]]}],
        }
        for host, other in (("shared", "spy"), ("mbp", "mbp"))
    ],
}
accounts = {"seraphynee": "desktop", "micha": "laptop", "chianyung": "mac"}
data = {
    "shared": {
        "passwords": accounts,
        "keys": {"api": {"test": "token"}, "ssh": {"workstation": {"users": accounts}}},
    },
    "vps": {"passwords": {"admin": "server"}},
}
for host in ("acerus", "esquire"):
    data[host] = {
        "keys": {
            "pat": "personal",
            "ssh": {
                "github": {"auth": {"ghspy-pub": "public"}, "signing": "signing"},
                "workstation": {"hosts": {host: "key"}},
            },
        }
    }
for host, value in data.items():
    dest = Path(f"secrets/{host}/secrets.yaml")
    dest.parent.mkdir(parents=True)
    dest.write_bytes(
        subprocess.check_output(
            [
                "sops",
                "encrypt",
                "--age",
                public["spy"],
                "--filename-override",
                str(dest),
                "--input-type",
                "json",
                "--output-type",
                "yaml",
            ],
            input=json.dumps(value).encode(),
        )
    )

Path(".sops.yaml").write_text(yaml.safe_dump(policy))
recipients = {name: public[name] for name in ("acerus", "esquire", "vps", "recovery")}
Path("public.json").write_text(json.dumps(recipients))
originals = {p: p.read_bytes() for p in Path(".").rglob("*.yaml")}
env = {
    "PATH": os.environ["PATH"],
    "HOME": str(root),
    "SOPS_AGE_KEY_FILE": str(root / "spy"),
}
subprocess.run(
    ["prepare-sops-migration", "public.json", candidate], env=env, check=True
)
assert all(path.read_bytes() == original for path, original in originals.items())
assert json.loads((candidate / "secrets/machines.json").read_text()) == {
    k: v for k, v in recipients.items() if k != "recovery"
}

for file, allowed in {
    "acerus/system": ["acerus"],
    "esquire/system": ["esquire"],
    "vps/secrets": ["vps"],
    "shared/secrets": ["spy", "cny"],
    "acerus/secrets": ["spy"],
    "esquire/secrets": ["spy"],
    "mbp/system": ["mbp", "cny"],
}.items():
    for name in sorted(public):
        proc = subprocess.run(
            [
                "sops",
                "decrypt",
                "--output-type",
                "json",
                candidate / f"secrets/{file}.yaml",
            ],
            env=dict(env, SOPS_AGE_KEY_FILE=str(root / name)),
            check=False,
            capture_output=True,
        )
        assert (proc.returncode == 0) == (name in allowed + ["recovery"]), (name, file)
        if name == "recovery":
            result = json.loads(proc.stdout)
    if file in ("acerus/system", "esquire/system"):
        assert set(result["passwords"]) == (
            {"seraphynee", "micha"} if file == "acerus/system" else {"seraphynee"}
        )
        assert set(result["keys"]) == {"ssh"}
        assert set(result["keys"]["ssh"]["github"]) == {"auth"}
    elif file == "shared/secrets":
        assert "passwords" not in result and result["keys"]["api"]["test"] == "token"
