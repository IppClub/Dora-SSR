"""Generate deterministic fixtures with Pillow; no network or external images."""
import sys
from pathlib import Path
from PIL import Image

root = Path(sys.argv[1])
root.mkdir(parents=True, exist_ok=True)
image = Image.new("RGBA", (4, 4))
colors = [(255, 0, 0, 255), (0, 255, 0, 128), (0, 0, 255, 64), (255, 255, 0, 255)]
image.putdata([colors[(x + y) % 4] for y in range(4) for x in range(4)])
image.save(root / "lossless.webp", lossless=True, exact=True)
image.save(root / "control.png")
opaque = Image.new("RGB", (16, 16), (80, 120, 160))
opaque.save(root / "lossy.webp", quality=95)
opaque.save(root / "control.jpg", quality=95)
image.save(root / "animation.webp", save_all=True, append_images=[image.transpose(Image.Transpose.FLIP_LEFT_RIGHT)], duration=100, loop=0, lossless=True)
data = (root / "lossless.webp").read_bytes()
(root / "truncated.webp").write_bytes(data[:len(data) // 2])
(root / "invalid.webp").write_bytes(b"RIFF\x10\x00\x00\x00WEBPinvalid")
(root / "webp-as-png.png").write_bytes(data)
print(root)
