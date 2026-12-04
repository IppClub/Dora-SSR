local root = os.projectdir()
local mbedtls = path.join(root, "Source/3rdParty/Godot/thirdparty/mbedtls")

target("dora-apk-crypto")
    set_kind("static")
    set_default(false)
    add_rules("mode.debug", "mode.release")
    set_languages(is_plat("windows") and "c11" or "gnu11")
    set_symbols("hidden")
    add_includedirs(path.join(mbedtls, "include"), path.join(root, "Source/Basic"))
    add_defines('MBEDTLS_CONFIG_FILE="DoraApkMbedTlsConfig.h"')
    if is_plat("windows") then
        add_cflags("/TC", {tools = "cl", force = true})
        add_syslinks("bcrypt")
        add_files(path.join(mbedtls, "library/platform.c"))
    end
    local sources = {
        "aes", "asn1parse", "asn1write", "bignum", "bignum_core",
        "constant_time", "ctr_drbg", "entropy", "entropy_poll", "md", "oid",
        "pk", "pk_wrap", "pkparse", "pkwrite", "platform_util", "rsa", "rsa_alt_helpers",
        "sha256", "x509", "x509_create", "x509write", "x509write_crt"
    }
    for _, source in ipairs(sources) do
        add_files(path.join(mbedtls, "library", source .. ".c"))
    end
target_end()
