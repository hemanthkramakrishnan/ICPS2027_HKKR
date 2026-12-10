"""Start batches and read results from a CODESYS controller over OPC UA (run on your Windows PC).

  py -m pip install asyncua
  py read_codesys.py --host plcpi.local --check            # connect, show device and nBatch
  py read_codesys.py --host plcpi.local --bench            # bench questions
  py read_codesys.py --host plcpi.local --start b1         # start batch b1 (writes PLC_PRG.nBatch)
  py read_codesys.py --host plcpi.local --batch b1         # read batch b1 when it is done
  py read_codesys.py --host plcpi.local --arm q3a          # divide-by-zero test Q3a (REAL), then bench
  add  --user NAME --password PW  if the controller asks for a login,
  add  --secure                   if it refuses unencrypted connections (picks the best encryption it offers),
  --endpoints                     lists the controller's connection and login options,
  add  --platform codesys_p2cds   on the AutomationDirect P2CDS-622 (default: codesys_pi).

Saves to results/hw/<platform>/<batch>/ in the same CSV format as the TwinCAT and Uno runs and
prints, per program, how many scans equal the 32-bit prediction. Reading changes nothing in the PLC;
only --start and --arm write (one variable each).
"""
import argparse, asyncio, csv, json, sys, time
from datetime import datetime, timezone
from pathlib import Path

try:
    from asyncua import Client, ua
except ImportError:
    sys.exit("asyncua is not installed: run  py -m pip install asyncua")

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
PKG = HERE / "codesys"
BATCHES = ["pilot", "b1", "b2", "b3", "b4", "ref"]
BENCH = ["q1_div_store", "q1_dint_store", "q1_compare", "q2_inc", "q2_mul_store", "q2_conv", "size_int",
         "q3a_armed", "q3a_ran", "q3a_result", "q3a_after", "q3b_armed", "q3b_ran", "q3b_result", "q3b_after"]
EXPECT = {"q1_div_store": "100 = 32-bit math, -31 = 16-bit", "q1_dint_store": "100000 = 32-bit, -31072 = 16-bit",
          "q1_compare": "True = 32-bit", "q2_inc": "-32768 = wraps, 32767 = saturates",
          "q2_mul_store": "-31072 = wraps, 32767 = saturates", "q2_conv": "4464 = wraps", "size_int": "2 bytes",
          "q3a_after": "True = kept running after REAL divide by zero",
          "q3b_after": "True = kept running after integer divide by zero"}


def num(x):
    return int(x) if isinstance(x, bool) else x


class Plc:
    def __init__(self, client):
        self.c = client; self.ns = None; self.dev = None

    async def find(self):
        """Find the device name and namespace index of |var| nodes (CODESYS names them '|var|<device>.Application...')."""
        objs = self.c.nodes.objects
        devices = []
        for ch in await objs.get_children():
            if (await ch.read_browse_name()).Name == "DeviceSet":
                devices = [(await d.read_browse_name()).Name for d in await ch.get_children()]
        names = await self.c.get_namespace_array()
        for dev in devices or ["CODESYS Control for Raspberry Pi SL"]:
            for ns in range(len(names)):
                try:
                    await self.c.get_node(f"ns={ns};s=|var|{dev}.Application.PLC_PRG.nBatch").read_value()
                    self.ns, self.dev = ns, dev
                    return
                except Exception:
                    pass
        sys.exit("Connected, but PLC_PRG.nBatch is not visible over OPC UA. Check RUN_SHEET.md step 6 "
                 "(Symbol Configuration with OPC UA, P_ programs ticked), build, and download again. "
                 f"Devices seen: {devices}")

    def node(self, path):
        return self.c.get_node(f"ns={self.ns};s=|var|{self.dev}.Application.{path}")

    async def read(self, path):
        return await self.node(path).read_value()

    async def write(self, path, value, vtype):
        await self.node(path).write_value(ua.DataValue(ua.Variant(value, vtype)))


async def run(a):
    url = f"opc.tcp://{a.host}:{a.port}"
    client = Client(url, timeout=30)
    if a.user:
        client.set_user(a.user); client.set_password(a.password or "")
    eps = await Client(url, timeout=30).connect_and_get_server_endpoints()
    if a.endpoints:
        for e in eps:
            toks = ", ".join(f"{ua.UserTokenType(t.TokenType).name}" + (f"[{t.SecurityPolicyUri.split('#')[-1]}]" if t.SecurityPolicyUri else "")
                             for t in e.UserIdentityTokens)
            print(f"  {e.SecurityPolicyUri.split('#')[-1]:24s} {ua.MessageSecurityMode(e.SecurityMode).name:15s} level {e.SecurityLevel:3d}  logins: {toks}")
        if not any(e.UserIdentityTokens for e in eps):
            print("No login methods offered: the OPC UA server has no certificate yet (RUN_SHEET step 8).")
        return
    if a.secure:
        from asyncua.crypto import security_policies as SP
        from asyncua.crypto.cert_gen import setup_self_signed_certificate
        from cryptography.x509.oid import ExtendedKeyUsageOID
        import socket
        known = {c.URI: c for c in (SP.SecurityPolicyAes256Sha256RsaPss, SP.SecurityPolicyAes128Sha256RsaOaep,
                                    SP.SecurityPolicyBasic256Sha256, SP.SecurityPolicyBasic256, SP.SecurityPolicyBasic128Rsa15)}
        usable = sorted((e for e in eps if e.SecurityPolicyUri in known and e.SecurityMode != ua.MessageSecurityMode.None_),
                        key=lambda e: (e.SecurityLevel, e.SecurityMode), reverse=True)
        if not usable:
            sys.exit("The controller offers no encrypted connection yet. On CODESYS this usually means its OPC UA server has no "
                     "certificate: View > Security Screen > Devices > your device > OPC UA Server > create certificate, "
                     "then restart the runtime (RUN_SHEET step 8).")
        ep = usable[0]
        cdir = HERE / "codesys" / ".client_cert"; cdir.mkdir(exist_ok=True)
        cert, key = cdir / "client.der", cdir / "client.pem"
        uri = "urn:plc-hw-gap:read_codesys"
        await setup_self_signed_certificate(key, cert, uri, socket.gethostname(),
                                            [ExtendedKeyUsageOID.CLIENT_AUTH], {"commonName": "plc-hw-gap reader"})
        client.application_uri = uri
        print(f"secure connection: {ep.SecurityPolicyUri.split('#')[-1]}, {ua.MessageSecurityMode(ep.SecurityMode).name}")
        await client.set_security(known[ep.SecurityPolicyUri], str(cert), str(key), mode=ep.SecurityMode)
    stamp = datetime.now(timezone.utc).isoformat(timespec="seconds")
    async with client:
        plc = Plc(client); await plc.find()
        nb = await plc.read("PLC_PRG.nBatch")
        print(f"connected to {url}: device '{plc.dev}', PLC_PRG.nBatch = {nb} "
              f"({'idle' if nb == 0 else BATCHES[nb - 1] if 1 <= nb <= len(BATCHES) else '?'})")
        if a.start:
            n = BATCHES.index(a.start) + 1
            await plc.write("PLC_PRG.nBatch", n, ua.VariantType.Int16)
            print(f"wrote PLC_PRG.nBatch := {n}  ({a.start} is running; about "
                  f"{json.load(open(PKG / a.start / 'manifest.json'))['total_minutes']} min)")
        if a.arm:
            await plc.write(f"P_Bench.{a.arm}_armed", True, ua.VariantType.Boolean)
            print(f"wrote P_Bench.{a.arm}_armed := TRUE; waiting 3 s")
            time.sleep(3)
            a.bench = True
        if a.bench:
            out = ROOT / "results" / "hw" / a.platform / "bench"; out.mkdir(parents=True, exist_ok=True)
            rows = []
            for n in BENCH:
                try:
                    v = await plc.read(f"P_Bench.{n}")
                except Exception as e:
                    v = f"unreadable ({type(e).__name__})"
                rows.append(dict(variable=n, value=v, meaning=EXPECT.get(n, "")))
                print(f"  {n:15s} = {v!s:12s} {EXPECT.get(n, '')}")
            f = out / f"bench_{stamp[:19].replace(':', '')}.csv"
            with open(f, "w", newline="") as fh:
                w = csv.DictWriter(fh, fieldnames=["variable", "value", "meaning"]); w.writeheader(); w.writerows(rows)
            print(f"saved {f}")
        if a.batch:
            pkg = PKG / a.batch; man = json.load(open(pkg / "manifest.json"))
            done = await plc.read(f"{man['main']}.bAllDone")
            if not done:
                print(f"WARNING: {man['main']}.bAllDone is FALSE - the run has not finished; reading what is there.")
            out = ROOT / "results" / "hw" / a.platform / a.batch; out.mkdir(parents=True, exist_ok=True)
            tot = same = 0
            for p in man["programs"]:
                M, L = p["M"], p["L"]
                try:
                    k_done = await plc.read(f"{p['prg']}.k")
                except Exception:
                    print(f"  {p['id']:28s} NOT VISIBLE (excluded from the build, or not ticked in Symbol Configuration) - skipped")
                    continue
                ins = {n: list(await plc.read(f"{p['prg']}.aIn_{n}")) for n, _ in p["inputs"]}
                outs = {n: list(await plc.read(f"{p['prg']}.aOut_{n}")) for n, _ in p["outputs"]}
                with open(out / f"{p['id']}.csv", "w", newline="") as fh:
                    w = csv.writer(fh)
                    w.writerow(["seq", "scan"] + [n for n, _ in p["inputs"]] + [n for n, _ in p["outputs"]])
                    for k in range(M):
                        w.writerow([k // L, k % L] + [num(ins[n][k]) for n, _ in p["inputs"]] + [num(outs[n][k]) for n, _ in p["outputs"]])
                pred = list(csv.reader(open(pkg / "predicted" / f"{p['id']}.csv")))[1:]
                vec = list(csv.reader(open(pkg / "vectors" / f"{p['id']}.csv")))[1:]
                bad_in = sum(1 for k in range(M) for j, (n, _) in enumerate(p["inputs"]) if int(vec[k][3 + j]) != num(ins[n][k]))
                ran = min(M, k_done)
                diff = {k for k in range(ran) for j, (n, _) in enumerate(p["outputs"]) if int(pred[k][2 + j]) != num(outs[n][k])}
                tot += ran; same += ran - len(diff)
                print(f"  {p['id']:28s} scans run {k_done}/{M}  inputs as sent: {'yes' if bad_in == 0 else f'NO ({bad_in})'}"
                      f"  outputs = 32-bit prediction: {ran - len(diff)}/{ran}")
            (out / "read_info.json").write_text(json.dumps(dict(read_utc=stamp, url=url, device=plc.dev, all_done=bool(done)), indent=1))
            print(f"all programs: {same}/{tot} scans equal to the prediction; saved to {out}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--host", required=True, help="the controller's IP address or name, e.g. plcpi.local")
    ap.add_argument("--port", type=int, default=4840)
    ap.add_argument("--user"); ap.add_argument("--password")
    ap.add_argument("--secure", action="store_true")
    ap.add_argument("--endpoints", action="store_true", help="list the controller's connection options and exit")
    ap.add_argument("--platform", default="codesys_pi")
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--bench", action="store_true")
    ap.add_argument("--start", choices=BATCHES)
    ap.add_argument("--batch", choices=BATCHES)
    ap.add_argument("--arm", choices=["q3a", "q3b"])
    a = ap.parse_args()
    try:
        asyncio.run(run(a))
    except OSError as e:
        if isinstance(e, __import__("socket").gaierror):
            sys.exit(f"Cannot find '{a.host}' on the network. Use the controller's IP address instead, e.g. --host 192.168.1.50")
        sys.exit(f"Cannot connect to {a.host}:{a.port} ({e}). Is the runtime running, and is OPC UA enabled (RUN_SHEET step 6)?")
    except Exception as e:
        name = type(e).__name__
        if name in ("BadIdentityTokenInvalid", "BadIdentityTokenRejected", "BadUserAccessDenied"):
            sys.exit("The controller wants a login. Add  --user <name> --password <pw>  (the device user you created "
                     "in CODESYS). If it still refuses, add --secure as well." if not a.user else
                     "The controller refused that user name and password. Check them (same as the CODESYS device login), "
                     "and try adding --secure.")
        if name == "BadSecurityChecksFailed":
            sys.exit("The controller does not trust this PC's reader certificate yet. In CODESYS: View > Security Screen > "
                     "Devices > your device > Quarantined certificates: move 'plc-hw-gap reader' to Trusted. Then run again.")
        if name.startswith("Bad"):
            sys.exit(f"The controller refused the connection: {name}. " + ("Send me this line." if a.secure else "Try adding --secure, then send me this line."))
        if isinstance(e, asyncio.TimeoutError):
            sys.exit(f"No answer from {a.host}:{a.port}. Check the IP address and that the PLC application is running.")
        raise
    except asyncio.TimeoutError:
        sys.exit(f"No answer from {a.host}:{a.port}. Check the IP address and that the PLC application is downloaded and running.")


if __name__ == "__main__":
    main()
