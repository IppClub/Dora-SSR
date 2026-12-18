#include "Const/Header.h"
#include "Audio/Microphone.h"
#include "Common/Async.h"
#include "SDL.h"

NS_DORA_BEGIN
Microphone::~Microphone() {
	close();
}

void Microphone::close() {
	cancelled = true;
	SDL_AudioStream* previous;
	{
		std::lock_guard lock(mutex);
		previous = std::exchange(stream, nullptr);
		status = State::Closed;
		data.clear();
	}
	if (previous) SDL_DestroyAudioStream(previous);
}

void Microphone::stopAfterError() {
	SDL_AudioStream* previous;
	{
		std::lock_guard lock(mutex);
		previous = std::exchange(stream, nullptr);
	}
	if (previous) SDL_DestroyAudioStream(previous);
}

void Microphone::receiveAudio(void* userdata, SDL_AudioStream* stream, int additional, int total) {
	DORA_UNUSED_PARAM(total);
	if (additional <= 0) return;
	auto& session = *static_cast<Microphone*>(userdata);
	std::lock_guard lock(session.mutex);
	if (session.status != State::Recording) {
		SDL_ClearAudioStream(stream);
		return;
	}
	const auto length = static_cast<size_t>(additional);
	if (length > session.capacity - session.data.size()) {
		session.error = "capture buffer overrun";
		session.status = State::Error;
		session.data.clear();
		SDL_ClearAudioStream(stream);
		// SDL invokes this callback with the stream locked. Destroy it after the callback returns.
		SharedAsyncThread.run([weak = session.weak_from_this()] {
			if (auto self = weak.lock()) self->stopAfterError();
		});
		return;
	}
	const auto offset = session.data.size();
	session.data.resize(offset + length);
	const int got = SDL_GetAudioStreamData(stream, session.data.data() + offset, additional);
	if (got <= 0) {
		session.data.resize(offset);
		return;
	}
	session.data.resize(offset + static_cast<size_t>(got));
}

std::shared_ptr<Microphone> Microphone::open(int rate, int channels, std::string name) {
	if (rate < 8000 || rate > 192000 || (channels != 1 && channels != 2)) return nullptr;
	auto session = std::make_shared<Microphone>();
	session->capacity = rate * channels * 2 * 2; // Two seconds of PCM16.
	session->data.reserve(session->capacity);
	SharedAsyncThread.run([session, rate, channels, name = std::move(name)]() {
		if (session->cancelled) return;
		{
			// SDL opens capture devices paused. On Android this can wait for a permission reply.
			static std::mutex audioOpenMutex;
			std::lock_guard openLock(audioOpenMutex);
			if (session->cancelled) return;
			if (SDL_WasInit(SDL_INIT_AUDIO)) {
				SDL_AudioSpec desired{};
				desired.format = SDL_AUDIO_S16LE;
				desired.channels = channels;
				desired.freq = rate;
				SDL_AudioDeviceID selected = SDL_AUDIO_DEVICE_DEFAULT_RECORDING;
				if (!name.empty()) {
					int count = 0;
					auto ids = SDL_GetAudioRecordingDevices(&count);
					selected = 0;
					for (int i = 0; i < count; ++i) {
						const char* label = SDL_GetAudioDeviceName(ids[i]);
						if (label && name == label) {
							selected = ids[i];
							break;
						}
					}
					SDL_free(ids);
				}
				if (!selected) SDL_SetError("Recording device not found: %s", name.c_str());
				SDL_AudioStream* stream = selected ? SDL_OpenAudioDeviceStream(
					selected, &desired, receiveAudio, session.get()) : nullptr;
				if (stream) {
					std::lock_guard lock(session->mutex);
					if (!session->cancelled) {
						session->stream = stream;
						session->status = State::Ready;
						return;
					}
				}
				if (stream) SDL_DestroyAudioStream(stream);
			} else {
				SDL_SetError("audio subsystem unavailable");
			}
		}
		{
			std::lock_guard lock(session->mutex);
			if (!session->cancelled) {
				session->error = SDL_GetError();
				session->status = State::Error;
				return;
			}
		}
	});
	return session;
}

Microphone::State Microphone::read(std::string& bytes) {
	auto& session = *this;
	bytes.clear();
	State current;
	{
		std::lock_guard lock(session.mutex);
		if (session.status == State::Ready) {
			session.status = State::Recording;
			if (!SDL_ResumeAudioStreamDevice(session.stream)) {
				session.error = SDL_GetError();
				session.status = State::Error;
			}
		}
		current = session.status;
		if (current == State::Recording) {
			bytes.assign(session.data);
			session.data.clear();
		} else if (current == State::Error) {
			bytes = session.error;
		}
	}
	return current;
}

std::vector<std::string> Microphone::devices(std::string& error) {
	error.clear();
	if (!SDL_WasInit(SDL_INIT_AUDIO)) {
		error = "audio subsystem unavailable";
		return {};
	}
	int count = 0;
	auto ids = SDL_GetAudioRecordingDevices(&count);
	if (!ids) {
		error = SDL_GetError();
		return {};
	}
	std::vector<std::string> names;
	for (int i = 0; i < count; ++i) {
		if (auto name = SDL_GetAudioDeviceName(ids[i])) names.emplace_back(name);
	}
	SDL_free(ids);
	return names;
}
NS_DORA_END
