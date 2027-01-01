local root = os.projectdir()
local mbedtls = path.join(root, "Source/3rdParty/Godot/thirdparty/mbedtls")
local psa = path.join(mbedtls, "tf-psa-crypto")

target("dora-apk-crypto")
    set_kind("static")
    set_default(false)
    add_rules("mode.debug", "mode.release")
    set_languages(is_plat("windows") and "c11" or "gnu11")
    set_symbols("hidden")
    add_includedirs(path.join(mbedtls, "include"), path.join(mbedtls, "library"), path.join(root, "Source/Basic"))
    for _, dir in ipairs({"include", "drivers/builtin/include", "core", "dispatch", "extras", "utilities", "platform", "drivers/builtin/src"}) do
        add_includedirs(path.join(psa, dir))
    end
    add_defines('MBEDTLS_CONFIG_FILE="DoraApkMbedTlsConfig.h"', 'TF_PSA_CRYPTO_CONFIG_FILE="DoraApkMbedTlsConfig.h"')
    if is_plat("windows") then
        add_cflags("/TC", {tools = "cl", force = true})
        add_syslinks("bcrypt")
    end
    local sources = {
        ["library"] = {"mbedtls_config", "x509", "x509_create", "x509_oid", "x509write", "x509write_crt"},
        ["tf-psa-crypto/core"] = {"psa_crypto", "psa_crypto_client", "psa_crypto_driver_wrappers_no_static",
            "psa_crypto_random", "psa_crypto_slot_management", "psa_util", "tf_psa_crypto_config"},
        ["tf-psa-crypto/drivers/builtin/src"] = {"aes", "bignum", "bignum_core", "cipher", "cipher_wrap", "ctr_drbg", "entropy", "entropy_poll",
            "psa_crypto_cipher", "psa_crypto_hash", "psa_crypto_rsa", "psa_util_internal", "rsa", "rsa_alt_helpers", "sha256"},
        ["tf-psa-crypto/extras"] = {"md", "pk", "pk_rsa", "pk_wrap", "pkparse", "pkwrite"},
        ["tf-psa-crypto/platform"] = {"platform", "platform_util"},
        ["tf-psa-crypto/utilities"] = {"asn1parse", "asn1write", "constant_time", "oid"}
    }
    for dir, files in pairs(sources) do
        for _, source in ipairs(files) do
            add_files(path.join(mbedtls, dir, source .. ".c"))
        end
    end
target_end()
