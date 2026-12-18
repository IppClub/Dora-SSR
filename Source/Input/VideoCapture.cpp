#include "Input/VideoCapture.h"
#include "SDL.h"

namespace Dora {
std::vector<VideoCapture::Device> VideoCapture::devices(std::string& error) {
	error.clear();
	if (!SDL_WasInit(SDL_INIT_CAMERA)) {
		error = "camera subsystem unavailable";
		return {};
	}
	int count = 0;
	std::unique_ptr<SDL_CameraID, decltype(&SDL_free)> ids(SDL_GetCameras(&count), SDL_free);
	if (!ids) {
		error = SDL_GetError();
		return {};
	}
	std::vector<Device> result;
	for (int i = 0; i < count; ++i) {
		auto id = ids.get()[i];
		auto name = SDL_GetCameraName(id);
		auto position = SDL_GetCameraPosition(id);
		result.push_back({id, name ? name : "", position == SDL_CAMERA_POSITION_FRONT_FACING ? "front"
			: position == SDL_CAMERA_POSITION_BACK_FACING ? "back" : "unknown"});
	}
	return result;
}

std::unique_ptr<VideoCapture> VideoCapture::open(const std::string& position, std::string& error) {
	auto list = devices(error);
	if (!error.empty()) return nullptr;
	for (const auto& device : list) {
		if (device.position == (position == "default" ? "back" : position))
			return open(device.id, error);
	}
	if (!list.empty() && position == "default") return open(list.front().id, error);
	error = "camera unavailable";
	return nullptr;
}

std::unique_ptr<VideoCapture> VideoCapture::open(uint32_t id, std::string& error) {
	error.clear();
	if (!id) {
		error = "invalid camera ID";
		return nullptr;
	}
	if (!SDL_WasInit(SDL_INIT_CAMERA)) {
		error = "camera subsystem unavailable";
		return nullptr;
	}
	auto session = std::unique_ptr<VideoCapture>(new VideoCapture(id));
	if (!SDL_AddEventWatch(watchCamera, session.get())) {
		error = SDL_GetError();
		return nullptr;
	}
	SDL_CameraSpec spec{};
	spec.format = SDL_PIXELFORMAT_RGBA32;
	spec.colorspace = SDL_COLORSPACE_SRGB;
	spec.width = 640;
	spec.height = 480;
	spec.framerate_numerator = 30;
	spec.framerate_denominator = 1;
	session->_camera = SDL_OpenCamera(id, &spec);
	if (!session->_camera) {
		error = SDL_GetError();
		return nullptr;
	}
	return session;
}

VideoCapture::~VideoCapture() {
	SDL_RemoveEventWatch(watchCamera, this);
	if (_camera) SDL_CloseCamera(_camera);
}

bool VideoCapture::watchCamera(void* context, SDL_Event* event) {
	auto& session = *static_cast<VideoCapture*>(context);
	if (event->type == SDL_EVENT_CAMERA_DEVICE_REMOVED && event->cdevice.which == session._id)
		session._disconnected = true;
	return true;
}

bool VideoCapture::read(Frame& result, std::string& status) {
	if (_disconnected) {
		status = "camera disconnected";
		return false;
	}
	status.clear();
	switch (SDL_GetCameraPermissionState(_camera)) {
		case SDL_CAMERA_PERMISSION_STATE_PENDING: status = "opening"; return false;
		case SDL_CAMERA_PERMISSION_STATE_DENIED: status = "camera permission denied"; return false;
		default: break;
	}
	SDL_ClearError();
	Uint64 timestamp = 0;
	auto release = [this](SDL_Surface* s) { SDL_ReleaseCameraFrame(_camera, s); };
	std::unique_ptr<SDL_Surface, decltype(release)> frame(SDL_AcquireCameraFrame(_camera, &timestamp), release);
	if (!frame) {
		status = *SDL_GetError() ? SDL_GetError() : "running";
		return false;
	}
	auto angle = SDL_GetFloatProperty(SDL_GetSurfaceProperties(frame.get()), SDL_PROP_SURFACE_ROTATION_FLOAT, 0);
	std::unique_ptr<SDL_Surface, decltype(&SDL_DestroySurface)> rotated(
		angle ? SDL_RotateSurface(frame.get(), angle) : nullptr, SDL_DestroySurface);
	auto surface = angle ? rotated.get() : frame.get();
	if (!surface) {
		status = SDL_GetError();
		return false;
	}
	int w = surface->w, h = surface->h;
	if (w <= 0 || h <= 0 || w > 2048 || h > 2048 || w * h > 2097152) {
		status = "invalid frame size";
		return false;
	}
	result.rgba.resize(static_cast<size_t>(w) * h * 4);
	if (!SDL_ConvertPixels(w, h, surface->format, surface->pixels, surface->pitch,
			SDL_PIXELFORMAT_RGBA32, result.rgba.data(), w * 4)) {
		status = SDL_GetError();
		return false;
	}
	result.width = w;
	result.height = h;
	result.timestampUs = timestamp / 1000;
	return true;
}
}
