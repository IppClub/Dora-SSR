"""Check hand-written device imports against the host ABI without hardware."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[3]
host = (root / "Source/Wasm/DeviceIO.hpp").read_text()
cs = (root / "Tools/dora-cs/DoraCS/Dora/DeviceIO.cs").read_text()
rust = (root / "Tools/dora-rust/dora/src/dora/device_io.rs").read_text()
types = {
    "int32_t": ("int", "i32"),
    "int64_t": ("long", "i64"),
    "float": ("float", "f32"),
    "double": ("double", "f64"),
    "void": ("void", "()"),
}
exports = re.findall(r"DORA_EXPORT (\w+) (\w+)\(([^)]*)\)", host)
assert exports
for result, name, args in exports:
    params = [types[arg.split()[0]] for arg in args.split(",")]
    assert f'mod.link_optional("*", "{name}", {name});' in host, name
    c = re.search(rf'extern (\w+) {name}\(([^)]*)\)', cs)
    assert c and c[1] == types[result][0], name
    assert [a.split()[0] for a in c[2].split(",")] == [p[0] for p in params], name
    r = re.search(rf'fn {name}\(([^)]*)\)(?: -> (\w+))?;', rust)
    assert r and (r[2] or "()") == types[result][1], name
    assert [a.split(":")[1].strip() for a in r[1].split(",") if a.strip()] == [p[1] for p in params], name

names = {entry[1] for entry in exports}
assert set(re.findall(r"extern \w+ (\w+)\(", cs)) == names
assert set(re.findall(r"fn (\w+)\(", rust.split('extern "C" {')[1].split("}")[0])) == names
print(f"{len(names)} device imports match in wasm3, Rust and C#")
