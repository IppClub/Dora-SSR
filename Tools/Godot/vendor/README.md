# Fixed Godot source and Dora delta

`Source/3rdParty/Godot/UPSTREAM.json` pins the current 4.7.2 upstream source archive and Git tree.
[SOURCE_DELTA.json](SOURCE_DELTA.json) records the current registered Dora delta,
not a new upstream version or an approval of runtime behavior.

The [read-only auditor](https://github.com/IppClub/Dora-Example/blob/master/Test/Godot/audit_vendor_provenance.py) verifies the fixed archive
against the fixed upstream Git tree, then checks
all current registered/non-ignored source against the declared delta. It also
emits and reconstructs the entire Dora patch in a temporary directory with zero
fuzz and zero offset. No upstream code, generator, or build is executed.

```sh
python3 $DORA_TEST_REPO/Test/Godot/audit_vendor_provenance.py \
  --archive /path/to/godot-4.7.2-stable.tar.gz \
  --upstream-git /path/to/cached-upstream.git \
  --output /path/to/fresh-audit
python3 $DORA_TEST_REPO/Test/Godot/test_vendor_provenance.py \
  --archive /path/to/godot-4.7.2-stable.tar.gz \
  --upstream-git /path/to/cached-upstream.git \
  --output /path/to/fresh-controls
```

The cached Git repository must contain the fixed upstream tree. The auditor
uses `git check-attr --source=HEAD` and checks the SHA-256 of the NUL-delimited
text/EOL attributes for all sorted upstream paths against the initial import.
This works in a shallow checkout and across history rewrites. Lazy fetching is
disabled. Normal builds require neither a source archive nor a Git checkout.

The auditor first verifies all 13,989 archive files against upstream Git,
including the 1,136 entries listed in `omitted_upstream_files`. Only upstream
documentation translations, editor translations and their extractable template,
and editor SVG icons qualify. The auditor derives the exact set from the pinned
tree independently of the registry. Restored assets, missing build scripts or
licenses, and any other unregistered differences fail verification. Keep the
Web IDE's own icons and the runtime API XML. Building the standalone upstream
editor requires restoring the excluded resources from its matching archive.

Canonicalization only follows text/EOL attributes verified against the fixed import. The
Windows/Mono files archived with CRLF map to the fixed Git LF blobs. Binary
and explicitly non-text files are not normalized. Paths, content and executable
bits remain checked. Unknown edits/additions, missing source or notices,
symlinks, unsafe paths and undeclared executable changes are rejected. Ignored
SCons caches and generated/build artifacts are outside this source inventory;
the audit does not establish that the raw directory is artifact-free.

After an authorized Dora source change, generate a proposal with the same
command plus `--propose` into a fresh directory. Inspect `proposal.json` and
`delta.patch`, update `SOURCE_DELTA.json` to the reviewed proposal, and rerun the
normal audit. Proposal mode produces no passed verification report. Schema 3 records
the EOL policy digest, exact omitted paths and all added or modified files.
When upgrading Godot, review the resource selection against the new archive,
update the pinned counts and attributes digest, and rerun both commands above.
Source/patch correctness, licenses of external SDKs,
ABI, actual builds and runtime acceptance remain separate checks.

The zlib suffix `1.3.1.2-audit` is present in the [fixed upstream source](https://raw.githubusercontent.com/godotengine/godot/ed1daf0bf001b61586d9930840f2f1394092c079/thirdparty/zlib/zlib.h).
It is not an unregistered Dora edit. The registered `thirdparty/` delta includes
`metal-cpp/Metal/MTLPrivate.hpp`: simulator builds use its existing dynamic symbol
lookup for optional Metal constants, because the simulator SDK omits the Metal IO
and tensor error domains. Device/macOS behavior and licenses remain unchanged.
The desktop Mbed TLS configuration also raises the supported RSA key size for Dora APK signing.
All other vendored `thirdparty/` source has the same canonical content and modes
as the fixed Godot tree.
