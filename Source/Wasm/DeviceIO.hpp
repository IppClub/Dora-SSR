#pragma once
#include "Audio/Microphone.h"
#include "Input/VideoCapture.h"
#include "Input/MotionSensor.h"
#include "Cache/QrImage.h"
#include "Cache/JpegEncoder.h"
#include "Cache/TextureCache.h"
#include "Http/XrtNetwork.h"
#include "Common/Async.h"

namespace Dora::DeviceIO {
// Sessions live on the logic thread. Never retain guest callbacks across unload.
struct Session {
	WasmInstance* owner = WasmInstance::current();
	std::shared_ptr<Microphone> mic;
	std::unique_ptr<VideoCapture> camera;
	std::unique_ptr<MotionSensor> sensor;
	std::vector<VideoCapture::Device> devices;
	VideoCapture::Frame frame;
	float axes[3] = {};
	std::string state = "opening", error, result;
	Ref<Texture2D> texture;

	~Session() {
		if (mic) mic->close();
	}
};

static thread_local std::unordered_map<int64_t, std::shared_ptr<Session>> sessions;
static int64_t add(std::shared_ptr<Session> s) {
	static thread_local int64_t next = 0;
	sessions.emplace(++next, std::move(s));
	return next;
}
static std::shared_ptr<Session> find(int64_t id) {
	auto it = sessions.find(id);
	return it != sessions.end() && it->second->owner == WasmInstance::current() ? it->second : nullptr;
}
static void clear(WasmInstance* owner) {
	for (auto it = sessions.begin(); it != sessions.end();) {
		if (it->second->owner == owner) it = sessions.erase(it);
		else ++it;
	}
}
static int64_t bytes(std::string value) {
	return r_cast<int64_t>(new std::string(std::move(value)));
}
static bool valid(int w, int h, size_t size, bool gray) {
	return w > 0 && h > 0 && w <= 2048 && h <= 2048 && w * h <= 2097152
		&& (size == size_t(w * h * 4) || (gray && size == size_t(w * h)));
}

}

extern "C" {
using namespace Dora;
DORA_EXPORT void device_close(int64_t id) {
	if (DeviceIO::find(id)) DeviceIO::sessions.erase(id);
}
DORA_EXPORT int64_t device_status(int64_t id) {
	auto s = DeviceIO::find(id);
	return DeviceIO::bytes(!s ? "closed" : !s->error.empty() ? "error" : s->state);
}
DORA_EXPORT int64_t device_error(int64_t id) {
	auto s = DeviceIO::find(id);
	return s && !s->error.empty() ? DeviceIO::bytes(s->error) : 0;
}
DORA_EXPORT int64_t device_list(int32_t video) {
	auto s = std::make_shared<DeviceIO::Session>();
	if (video) s->devices = VideoCapture::devices(s->error);
	else for (auto& name : Microphone::devices(s->error)) s->devices.push_back({0, name, ""});
	return DeviceIO::add(s);
}
DORA_EXPORT int32_t device_count(int64_t id) {
	auto s = DeviceIO::find(id);
	return s ? s_cast<int32_t>(s->devices.size()) : 0;
}
DORA_EXPORT int32_t device_id(int64_t id, int32_t index) {
	auto s = DeviceIO::find(id);
	return s && size_t(index) < s->devices.size() ? s_cast<int32_t>(s->devices[index].id) : 0;
}
DORA_EXPORT int64_t device_label(int64_t id, int32_t index, int32_t position) {
	auto s = DeviceIO::find(id);
	if (!s || size_t(index) >= s->devices.size()) return 0;
	auto& item = s->devices[index];
	return DeviceIO::bytes(position ? item.position : item.name);
}
DORA_EXPORT int64_t microphone_open(int32_t rate, int32_t channels, int64_t name) {
	auto s = std::make_shared<DeviceIO::Session>();
	s->mic = Microphone::open(rate, channels, *Str_From(name));
	if (!s->mic) s->error = "invalid microphone settings";
	return DeviceIO::add(s);
}
DORA_EXPORT int64_t video_capture_open(int32_t camera, int64_t position) {
	auto selector = Str_From(position);
	auto s = std::make_shared<DeviceIO::Session>();
	s->camera = camera ? VideoCapture::open(uint32_t(camera), s->error) : VideoCapture::open(*selector, s->error);
	return DeviceIO::add(s);
}
DORA_EXPORT int64_t motion_sensor_open(int32_t gyro) {
	auto s = std::make_shared<DeviceIO::Session>();
	s->sensor = MotionSensor::open(gyro ? MotionSensor::Kind::Gyroscope : MotionSensor::Kind::Accelerometer, s->error);
	if (s->sensor) s->state = "ready";
	return DeviceIO::add(s);
}
DORA_EXPORT int64_t device_read(int64_t id) {
	auto s = DeviceIO::find(id);
	if (!s) return 0;
	s->error.clear();
	if (s->mic) {
		std::string data;
		switch (s->mic->read(data)) {
			case Microphone::State::Opening: s->state = "opening"; break;
			case Microphone::State::Ready: s->state = "ready"; break;
			case Microphone::State::Recording: s->state = "recording"; return DeviceIO::bytes(std::move(data));
			case Microphone::State::Error: s->error = data; break;
			case Microphone::State::Closed: s->state = "closed"; break;
		}
	} else if (s->camera) {
		if (s->camera->read(s->frame, s->state)) {
			s->state = "running";
			return DeviceIO::bytes(std::move(s->frame.rgba));
		}
		if (s->state != "opening" && s->state != "running") s->error = s->state;
	}
	return 0;
}
DORA_EXPORT int32_t video_capture_width(int64_t id) {
	auto s = DeviceIO::find(id);
	return s ? s->frame.width : 0;
}
DORA_EXPORT int32_t video_capture_height(int64_t id) {
	auto s = DeviceIO::find(id);
	return s ? s->frame.height : 0;
}
DORA_EXPORT int64_t video_capture_timestamp(int64_t id) {
	auto s = DeviceIO::find(id);
	return s ? s_cast<int64_t>(s->frame.timestampUs) : 0;
}
DORA_EXPORT int32_t motion_sensor_read(int64_t id) {
	auto s = DeviceIO::find(id);
	if (!s || !s->sensor) return 0;
	s->error.clear();
	return s->sensor->read(s->axes, s->error);
}
DORA_EXPORT float motion_sensor_axis(int64_t id, int32_t axis) {
	auto s = DeviceIO::find(id);
	return s && axis >= 0 && axis < 3 ? s->axes[axis] : 0;
}
DORA_EXPORT int64_t crypto_hmac_sha256(int64_t key, int64_t data) {
	auto k = Str_From(key), d = Str_From(data);
	char digest[65];
	return DoraXrtHmacSha256Hex(k->data(), k->size(), d->data(), d->size(), digest) ? DeviceIO::bytes(digest) : 0;
}
DORA_EXPORT int64_t texture2d_from_rgba(int64_t data, int32_t w, int32_t h) {
	auto pixels = Str_From(data);
	if (!DeviceIO::valid(w, h, pixels->size(), false)) return 0;
	return Object_From(Texture2D::fromRgba(pixels->data(), pixels->size(), w, h));
}
DORA_EXPORT int32_t texture2d_update(int64_t texture, int64_t data) {
	auto pixels = Str_From(data);
	return texture && r_cast<Texture2D*>(texture)->update(pixels->data(), pixels->size());
}
DORA_EXPORT int64_t image_process(int64_t data, int32_t w, int32_t h, int32_t qr, int32_t background) {
	auto pixels = Str_From(data);
	auto operation = qr ? decodeQr : encodeJpeg;
	if (!background) {
		if (!DeviceIO::valid(w, h, pixels->size(), qr)) return 0;
		auto value = operation(*pixels, w, h);
		return value.empty() ? 0 : DeviceIO::bytes(std::move(value));
	}
	auto s = std::make_shared<DeviceIO::Session>();
	if (!DeviceIO::valid(w, h, pixels->size(), qr)) s->error = "invalid pixel buffer";
	else SharedAsyncThread.run([data = std::move(*pixels), w, h, operation] {
		return Values::alloc(operation(data, w, h));
	}, [weak = std::weak_ptr(s)](Own<Values> result) {
		if (auto job = weak.lock()) {
			result->get(job->result);
			job->state = "done";
		}
	});
	return DeviceIO::add(s);
}
DORA_EXPORT int64_t image_decode_png_async(int64_t data) {
	auto s = std::make_shared<DeviceIO::Session>();
	SharedTextureCache.decodeAsync(std::move(*Str_From(data)), [weak = std::weak_ptr(s)](Texture2D* texture) {
		if (auto job = weak.lock()) {
			job->texture = texture;
			job->state = "done";
		}
	});
	return DeviceIO::add(s);
}
DORA_EXPORT int64_t image_job_bytes(int64_t id) {
	auto s = DeviceIO::find(id);
	return s && !s->result.empty() ? DeviceIO::bytes(s->result) : 0;
}
DORA_EXPORT int64_t image_job_texture(int64_t id) {
	auto s = DeviceIO::find(id);
	return s ? Object_From(s->texture) : 0;
}
}

static void linkDeviceIO(wasm3::module3& mod) {
	mod.link_optional("*", "device_close", device_close);
	mod.link_optional("*", "device_status", device_status);
	mod.link_optional("*", "device_error", device_error);
	mod.link_optional("*", "device_list", device_list);
	mod.link_optional("*", "device_count", device_count);
	mod.link_optional("*", "device_id", device_id);
	mod.link_optional("*", "device_label", device_label);
	mod.link_optional("*", "microphone_open", microphone_open);
	mod.link_optional("*", "video_capture_open", video_capture_open);
	mod.link_optional("*", "motion_sensor_open", motion_sensor_open);
	mod.link_optional("*", "device_read", device_read);
	mod.link_optional("*", "video_capture_width", video_capture_width);
	mod.link_optional("*", "video_capture_height", video_capture_height);
	mod.link_optional("*", "video_capture_timestamp", video_capture_timestamp);
	mod.link_optional("*", "motion_sensor_read", motion_sensor_read);
	mod.link_optional("*", "motion_sensor_axis", motion_sensor_axis);
	mod.link_optional("*", "crypto_hmac_sha256", crypto_hmac_sha256);
	mod.link_optional("*", "texture2d_from_rgba", texture2d_from_rgba);
	mod.link_optional("*", "texture2d_update", texture2d_update);
	mod.link_optional("*", "image_process", image_process);
	mod.link_optional("*", "image_decode_png_async", image_decode_png_async);
	mod.link_optional("*", "image_job_bytes", image_job_bytes);
	mod.link_optional("*", "image_job_texture", image_job_texture);
}
