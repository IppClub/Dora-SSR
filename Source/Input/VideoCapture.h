#pragma once
#include <atomic>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

struct SDL_Camera;
union SDL_Event;
namespace Dora {
class VideoCapture {
public:
	struct Device {
		uint32_t id;
		std::string name;
		std::string position;
	};
	struct Frame {
		std::string rgba;
		int width = 0, height = 0;
		uint64_t timestampUs = 0;
	};
	static std::vector<Device> devices(std::string& error);
	static std::unique_ptr<VideoCapture> open(uint32_t id, std::string& error);
	static std::unique_ptr<VideoCapture> open(const std::string& position, std::string& error);
	~VideoCapture();
	VideoCapture(const VideoCapture&) = delete;
	VideoCapture& operator=(const VideoCapture&) = delete;
	bool read(Frame& frame, std::string& status);
private:
	explicit VideoCapture(uint32_t id) : _id(id) { }
	static bool watchCamera(void* context, SDL_Event* event);
	uint32_t _id;
	SDL_Camera* _camera = nullptr;
	std::atomic_bool _disconnected{false};
};
}
