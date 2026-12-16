#pragma once
#include <atomic>
#include <memory>
#include <mutex>
#include <string>
#include <vector>
struct SDL_AudioStream;
namespace Dora {
class Microphone {
public:
	enum class State { Opening, Ready, Recording, Error, Closed };
	static std::vector<std::string> devices(std::string& error);
	static std::shared_ptr<Microphone> open(int rate, int channels, std::string name);
	State read(std::string& data);
	void close();
	~Microphone();

private:
	static void receiveAudio(void* userdata, SDL_AudioStream* stream, int additional, int total);
	std::mutex mutex;
	std::atomic_bool cancelled = false;
	State status = State::Opening;
	SDL_AudioStream* stream = nullptr;
	size_t capacity = 0;
	std::string error;
	std::string data;
};
}
