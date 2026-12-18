#include "Const/Header.h"
#include "Lua/LuaRemixVoice.h"
#include "Audio/Microphone.h"

#include "Common/Async.h"
#include "SDL.h"

#if BX_PLATFORM_ANDROID
#include <jni.h>
#endif

extern "C" {
#include "lua.h"
#include "lauxlib.h"
}

NS_DORA_BEGIN

namespace {
constexpr char CaptureType[] = "Dora.Microphone";
constexpr int sampleRate = 16000;
constexpr size_t maxWavSize = 44 + sampleRate * 2 * 61;
struct VoiceSession {
	std::shared_ptr<Microphone> microphone;
	std::atomic_bool cancelled = false;
	bool remix = false;
	std::mutex mutex;
	const char* status = nullptr;
	std::string data;

	void finishRecording(const char* next) {
		microphone->close();
		std::lock_guard lock(mutex);
		status = next;
		data.clear();
	}
};
using SessionPtr = std::shared_ptr<VoiceSession>;

#if BX_PLATFORM_ANDROID
jlong androidUploadId(VoiceSession& session) {
	return static_cast<jlong>(reinterpret_cast<intptr_t>(&session.cancelled));
}

std::string postAndroidRemixVoice(VoiceSession& session, const std::string& authorization,
	const std::string& contentType, const std::string& body) {
	auto* env = static_cast<JNIEnv*>(SDL_GetAndroidJNIEnv());
	if (!env || env->PushLocalFrame(8) < 0) return {};
	auto activity = static_cast<jobject>(SDL_GetAndroidActivity());
	std::string result;
	if (activity) {
		auto cls = env->GetObjectClass(activity);
		auto post = env->GetStaticMethodID(cls, "postRemixVoice", "(JLjava/lang/String;Ljava/lang/String;[B)[B");
		if (post) {
			auto size = static_cast<jsize>(body.size());
			auto data = env->NewByteArray(size);
			auto auth = data ? env->NewStringUTF(authorization.c_str()) : nullptr;
			auto type = auth ? env->NewStringUTF(contentType.c_str()) : nullptr;
			if (type) {
				env->SetByteArrayRegion(data, 0, size, reinterpret_cast<const jbyte*>(body.data()));
				if (!env->ExceptionCheck()) {
					auto response = static_cast<jbyteArray>(env->CallStaticObjectMethod(cls, post, androidUploadId(session), auth, type, data));
					if (!env->ExceptionCheck() && response) {
						result.resize(env->GetArrayLength(response));
						env->GetByteArrayRegion(response, 0, static_cast<jsize>(result.size()), reinterpret_cast<jbyte*>(result.data()));
					}
				}
			}
		}
	}
	if (env->ExceptionCheck()) { env->ExceptionClear(); result.clear(); }
	env->PopLocalFrame(nullptr);
	return result;
}

void cancelAndroidRemixVoice(VoiceSession& session) {
	auto* env = static_cast<JNIEnv*>(SDL_GetAndroidJNIEnv());
	if (!env || env->PushLocalFrame(2) < 0) return;
	if (auto activity = static_cast<jobject>(SDL_GetAndroidActivity())) {
		auto cls = env->GetObjectClass(activity);
		if (auto cancel = env->GetStaticMethodID(cls, "cancelRemixVoiceUpload", "(J)V")) {
			env->CallStaticVoidMethod(cls, cancel, androidUploadId(session));
		}
	}
	if (env->ExceptionCheck()) env->ExceptionClear();
	env->PopLocalFrame(nullptr);
}
#endif

SessionPtr& getSession(lua_State* L) {
	return *static_cast<SessionPtr*>(luaL_checkudata(L, 1, CaptureType));
}

int openCapture(lua_State* L, int rate, int channels, std::string name, bool remix = false) {
	auto session = std::make_shared<VoiceSession>();
	session->microphone = Microphone::open(rate, channels, std::move(name));
	session->remix = remix;
	new (lua_newuserdatauv(L, sizeof(SessionPtr), 0)) SessionPtr(session);
	luaL_setmetatable(L, CaptureType);
	return 1;
}

int pollVoice(lua_State* L) {
	std::string data;
	auto& session = *getSession(L);
	const char* name;
	{
		std::lock_guard lock(session.mutex);
		name = session.status;
		if (name) data.swap(session.data);
	}
	if (!name) {
		switch (session.microphone->read(data)) {
			case Microphone::State::Opening:
			case Microphone::State::Ready: name = "opening"; break;
			case Microphone::State::Recording: name = "recording"; break;
			case Microphone::State::Error: name = "error"; break;
			case Microphone::State::Closed: name = "closed"; break;
		}
	}
	lua_pushstring(L, name);
	if (data.empty()) return 1;
	lua_pushlstring(L, data.data(), data.size());
	return 2;
}

int startCapture(lua_State* L) {
	const auto rate = luaL_optinteger(L, 1, 48000);
	const auto channels = luaL_optinteger(L, 2, 1);
	luaL_argcheck(L, rate >= 8000 && rate <= 192000, 1, "expected 8000..192000 Hz");
	luaL_argcheck(L, channels == 1 || channels == 2, 2, "expected one or two channels");
	return openCapture(L, static_cast<int>(rate), static_cast<int>(channels), luaL_optstring(L, 3, ""));
}

int listInputs(lua_State* L) {
	std::string error;
	auto names = Microphone::devices(error);
	if (!error.empty()) return luaL_error(L, "%s", error.c_str());
	lua_createtable(L, static_cast<int>(names.size()), 0);
	int index = 1;
	for (const auto& name : names) {
		lua_pushstring(L, name.c_str());
		lua_rawseti(L, -2, index++);
	}
	return 1;
}

#if BX_PLATFORM_OSX || BX_PLATFORM_IOS || BX_PLATFORM_ANDROID
int startVoice(lua_State* L) { return openCapture(L, sampleRate, 1, {}, true); }

int transcribeVoice(lua_State* L) {
	auto session = getSession(L);
	size_t keyLength;
	const char* key = luaL_checklstring(L, 2, &keyLength);
	size_t audioLength;
	const char* audio = luaL_checklstring(L, 3, &audioLength);
	if (session->cancelled || keyLength == 0 || audioLength <= 44 || audioLength > maxWavSize
		|| std::string_view(key, keyLength).find_first_of(std::string_view("\0\r\n", 3)) != std::string_view::npos) {
		session->finishRecording("error");
		return 0;
	}

	session->finishRecording("transcribing");
	SharedAsyncThread.run([session, authorization = "Bearer " + std::string(key, keyLength),
							  wav = std::string(audio, audioLength)]() {
		if (session->cancelled) return;
		constexpr char boundary[] = "dora-remix-dictation-";
		std::string delimiter(boundary);
		while (wav.find(delimiter) != std::string::npos) delimiter += 'x';
		const auto contentType = "multipart/form-data; boundary=" + delimiter;
		auto body = "--" + delimiter + "\r\nContent-Disposition: form-data; name=\"file\"; filename=\"speech.wav\""
			"\r\nContent-Type: audio/wav\r\n\r\n" + wav + "\r\n--" + delimiter + "--\r\n";
#if BX_PLATFORM_ANDROID
		auto result = postAndroidRemixVoice(*session, authorization, contentType, body);
#else
		auto result = postAppleRemixVoice(authorization, contentType, body, session->cancelled);
#endif
		std::lock_guard lock(session->mutex);
		if (!session->cancelled) {
			session->status = result.empty() ? "error" : "complete";
			session->data = std::move(result);
		}
	});
	return 0;
}

#endif
int cancelVoice(lua_State* L) {
	auto& session = *getSession(L);
	if (session.cancelled.exchange(true)) return 0;
#if BX_PLATFORM_ANDROID
	if (session.remix) cancelAndroidRemixVoice(session);
#endif
	session.finishRecording("closed");
	return 0;
}

int freeVoice(lua_State* L) {
	cancelVoice(L);
	std::destroy_at(&getSession(L));
	return 0;
}
}

#if BX_PLATFORM_ANDROID
extern "C" JNIEXPORT jboolean JNICALL Java_org_ippclub_dorassr_MainActivity_nativeRemixVoiceUploadCancelled(
	JNIEnv*, jclass, jlong requestId) {
	return reinterpret_cast<const std::atomic_bool*>(static_cast<intptr_t>(requestId))->load() ? JNI_TRUE : JNI_FALSE;
}
#endif

static void registerCapture(lua_State* L) {
	luaL_newmetatable(L, CaptureType);
	const luaL_Reg methods[] = {{"read", pollVoice}, {"close", cancelVoice}, {nullptr, nullptr}};
	luaL_newlib(L, methods);
	lua_setfield(L, -2, "__index");
	lua_pushcfunction(L, cancelVoice);
	lua_setfield(L, -2, "__close");
	lua_pushcfunction(L, freeVoice);
	lua_setfield(L, -2, "__gc");
	lua_pop(L, 1);
}

int luaopen_dora_capture(lua_State* L) {
	registerCapture(L);
	const luaL_Reg functions[] = {
		{"audioDevices", listInputs}, {"openAudio", startCapture}, {nullptr, nullptr}
	};
	luaL_newlib(L, functions);
	registerVideoCapture(L);
	return 1;
}

int luaopen_dora_remix_voice(lua_State* L) {
#if BX_PLATFORM_OSX || BX_PLATFORM_IOS || BX_PLATFORM_ANDROID
	registerCapture(L);
	const luaL_Reg functions[] = {
		{"start", startVoice}, {"poll", pollVoice}, {"transcribe", transcribeVoice}, {"cancel", cancelVoice}, {nullptr, nullptr}
	};
	luaL_newlib(L, functions);
#else
	lua_newtable(L);
#endif
	return 1;
}

NS_DORA_END
