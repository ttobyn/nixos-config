import argparse
import ipaddress
import json
import subprocess
import sys
import urllib.request

URL = "https://api.steampowered.com/ISteamApps/GetSDRConfig/v1?appid=730"
TABLE = "cs2picker"


def load_pops(source):
    if source:
        with open(source, "rb") as f:
            data = json.load(f)
    else:
        with urllib.request.urlopen(URL, timeout=20) as resp:
            data = json.load(resp)
    if not data.get("success", True) or not isinstance(data.get("pops"), dict):
        raise SystemExit("unexpected API response")
    pops = {k: v for k, v in data["pops"].items() if isinstance(v, dict) and v.get("relays")}
    if not pops:
        raise SystemExit("API response contains no relays")
    return pops


def relay_ips(pop):
    ips = set()
    for relay in pop["relays"]:
        raw = relay.get("ipv4")
        if not raw:
            continue
        ips.add(str(ipaddress.IPv4Address(raw)))
    return ips


def build_ruleset(pops, allowed):
    unknown = sorted(set(allowed) - set(pops))
    if unknown:
        raise SystemExit(
            "unknown regions: " + ", ".join(unknown) + "\nrun 'cs2-picker list' for valid keys"
        )
    blocked = set()
    kept = set()
    for key, pop in pops.items():
        if key in allowed:
            kept |= relay_ips(pop)
        else:
            blocked |= relay_ips(pop)
    blocked -= kept
    ordered = sorted(blocked, key=lambda ip: int(ipaddress.IPv4Address(ip)))
    elements = ""
    if ordered:
        elements = "        elements = { " + ", ".join(ordered) + " }\n"
    return (
        f"add table inet {TABLE}\n"
        f"delete table inet {TABLE}\n"
        f"table inet {TABLE} {{\n"
        "    set blocked {\n"
        "        type ipv4_addr\n"
        f"{elements}"
        "    }\n"
        "    chain output {\n"
        "        type filter hook output priority filter; policy accept;\n"
        "        ip daddr @blocked drop\n"
        "    }\n"
        "}\n"
    ), len(ordered)


def run_nft(nft, ruleset):
    subprocess.run([nft, "-f", "-"], input=ruleset, text=True, check=True)


def main():
    parser = argparse.ArgumentParser(prog="cs2-picker")
    parser.add_argument("--nft", default="nft")
    parser.add_argument("--source")
    sub = parser.add_subparsers(dest="cmd", required=True)
    sub.add_parser("list")
    for name in ("apply", "print"):
        p = sub.add_parser(name)
        p.add_argument("--allow", required=True)
    sub.add_parser("remove")
    args = parser.parse_args()

    if args.cmd == "list":
        pops = load_pops(args.source)
        for key in sorted(pops):
            print(f"{key}\t{pops[key].get('desc', '')}\t{len(relay_ips(pops[key]))} relays")
        return

    if args.cmd == "remove":
        run_nft(args.nft, f"add table inet {TABLE}\ndelete table inet {TABLE}\n")
        return

    allowed = {a.strip() for a in args.allow.split(",") if a.strip()}
    if not allowed:
        raise SystemExit("no regions given")
    ruleset, count = build_ruleset(load_pops(args.source), allowed)
    if args.cmd == "print":
        sys.stdout.write(ruleset)
        return
    run_nft(args.nft, ruleset)
    print(f"blocking {count} relay addresses, allowing: {', '.join(sorted(allowed))}")


if __name__ == "__main__":
    main()
