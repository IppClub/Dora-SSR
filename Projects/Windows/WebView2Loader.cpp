// Runtime ABI used by Microsoft's WebView2LoaderStatic.lib (SDK 1.0.2903.40).
// Only the loader uses these MSVC names. Dora and its plugins use libc++.
#if defined(__MINGW32__)
#include <windows.h>
#include <bcrypt.h>
#include <intrin.h>
#include <limits.h>
#include <new>

extern "C" {
// The loader checks its stack cookie on return. Seed it before the first
// WebView call and fail closed on RNG failure or a corrupt stack.
uintptr_t __security_cookie = [] {
	uintptr_t value;
	if (BCryptGenRandom(nullptr, reinterpret_cast<PUCHAR>(&value), sizeof(value),
			BCRYPT_USE_SYSTEM_PREFERRED_RNG) < 0 || !value)
		__fastfail(FAST_FAIL_FATAL_APP_EXIT);
	return value;
}();

#ifdef _WIN64
void __security_check_cookie(uintptr_t value) {
#else
// x86 MSVC addresses the TLS vector through FS:[__tls_array].
asm(".globl __tls_array\n.set __tls_array, 0x2c");
void __fastcall __security_check_cookie(uintptr_t value) {
#endif
	if (value != __security_cookie) __fastfail(FAST_FAIL_STACK_COOKIE_CHECK_FAILURE);
}

// MSVC local-static guards start at zero, use -1 during initialization
// and publish a negative epoch on completion. The loader reads native TLS
// directly for its fast path. All slow-path transitions share this lock.
__thread int _Init_thread_epoch = INT_MIN;
static int globalEpoch = INT_MIN;
static SRWLOCK guardLock = SRWLOCK_INIT;
static CONDITION_VARIABLE guardReady = CONDITION_VARIABLE_INIT;

void _Init_thread_header(int* guard) {
	AcquireSRWLockExclusive(&guardLock);
	while (*guard == -1)
		SleepConditionVariableSRW(&guardReady, &guardLock, INFINITE, 0);
	if (*guard == 0) *guard = -1;
	else _Init_thread_epoch = globalEpoch;
	ReleaseSRWLockExclusive(&guardLock);
}

void _Init_thread_footer(int* guard) {
	AcquireSRWLockExclusive(&guardLock);
	*guard = _Init_thread_epoch = ++globalEpoch;
	ReleaseSRWLockExclusive(&guardLock);
	WakeAllConditionVariable(&guardReady);
}

// Map the four allocation entry points to matching libc++ pairs.
#ifdef _WIN64
void* loaderNew(size_t, const void*) asm("??2@YAPEAX_KAEBUnothrow_t@std@@@Z");
void loaderDelete(void*) asm("??3@YAXPEAX@Z");
void* loaderNewArray(size_t) noexcept asm("??_U@YAPEAX_K@Z");
void loaderDeleteArray(void*) asm("??_V@YAXPEAX@Z");
#else
void* loaderNew(size_t, const void*) asm("??2@YAPAXIABUnothrow_t@std@@@Z");
void loaderDelete(void*) asm("??3@YAXPAX@Z");
void* loaderNewArray(size_t) noexcept asm("??_U@YAPAXI@Z");
void loaderDeleteArray(void*) asm("??_V@YAXPAX@Z");
#endif
extern const unsigned char loaderNothrow asm("?nothrow@std@@3Unothrow_t@1@B") = 0;
void* loaderNew(size_t size, const void*) { return ::operator new(size, std::nothrow); }
void loaderDelete(void* ptr) { ::operator delete(ptr); }
void* loaderNewArray(size_t size) noexcept { return ::operator new[](size); }
void loaderDeleteArray(void* ptr) { ::operator delete[](ptr); }
}
#endif
