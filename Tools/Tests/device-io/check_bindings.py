"""Check device and input imports against the host ABI without hardware."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[3]
exports_pattern = r"DORA_EXPORT (\w+) (\w+)\(([^)]*)\)"
types = {
    "int32_t": ("int", "i32"),
    "int64_t": ("long", "i64"),
    "float": ("float", "f32"),
    "double": ("double", "f64"),
    "void": ("void", "()"),
}
cs_aliases = {"int32_t": "int", "int64_t": "long"}


def args(text):
    return [arg.strip() for arg in text.split(",") if arg.strip()]


def check(host_path, cs_name, rust_name, names=None):
    host = (root / host_path).read_text()
    cs = (root / f"Tools/dora-cs/DoraCS/Dora/{cs_name}.cs").read_text()
    rust = (root / f"Tools/dora-rust/dora/src/dora/{rust_name}.rs").read_text()
    exports = {name: (result, params) for result, name, params in re.findall(exports_pattern, host)}
    if names is None:
        names = set(exports)
        assert set(re.findall(r"extern \w+ (\w+)\(", cs)) == names
        assert set(re.findall(r"fn (\w+)\(", rust.split('extern "C" {')[1].split("}")[0])) == names

    for name in names:
        result, parameters = exports[name]
        expected = [types[arg.split()[0]] for arg in args(parameters)]
        assert f'mod.link_optional("*", "{name}", {name});' in host, name
        c = re.search(rf"extern (\w+) {name}\(([^)]*)\)", cs)
        assert c and cs_aliases.get(c[1], c[1]) == types[result][0], name
        c_types = [arg.split()[0] for arg in args(c[2])]
        assert [cs_aliases.get(t, t) for t in c_types] == [t[0] for t in expected], name
        r = re.search(rf"fn {name}\(([^)]*)\)(?: -> (\w+))?;", rust)
        assert r and (r[2] or "()") == types[result][1], name
        assert [a.split(":")[1].strip() for a in args(r[1])] == [t[1] for t in expected], name
    return len(names)


count = check("Source/Wasm/DeviceIO.hpp", "DeviceIO", "device_io")
count += check("Source/Wasm/Dora/ApplicationWasm.hpp", "App", "app",
               ["application_get_system_theme", "application_get_device_form_factor"])
count += check("Source/Wasm/Dora/KeyboardWasm.hpp", "Keyboard", "keyboard", ["keyboard_is_connected"])
count += check("Source/Wasm/Dora/MouseWasm.hpp", "Mouse", "mouse", ["mouse_is_connected"])
count += check("Source/Wasm/Dora/ControllerWasm.hpp", "Controller", "controller", [
    "controller_get_ids", "controller_get_name", "controller_get_button_label",
    "controller_get_connection_state", "controller_get_battery_percent", "controller_vibrate",
])
print(f"{count} device and input imports match in wasm3, Rust and C#")
