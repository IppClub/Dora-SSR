#include "Input/MotionSensor.h"
#include "SDL.h"

namespace Dora {
std::unique_ptr<MotionSensor> MotionSensor::open(Kind kind, std::string& error) {
	error.clear();
	if (!SDL_WasInit(SDL_INIT_SENSOR) && !SDL_InitSubSystem(SDL_INIT_SENSOR)) {
		error = SDL_GetError();
		return nullptr;
	}
	int count = 0;
	std::unique_ptr<SDL_SensorID, decltype(&SDL_free)> ids(SDL_GetSensors(&count), SDL_free);
	if (!ids) {
		error = SDL_GetError();
		return nullptr;
	}
	auto type = kind == Kind::Accelerometer ? SDL_SENSOR_ACCEL : SDL_SENSOR_GYRO;
	for (int i = 0; i < count; ++i) {
		if (SDL_GetSensorTypeForID(ids.get()[i]) != type) continue;
		auto sensor = SDL_OpenSensor(ids.get()[i]);
		if (sensor) return std::unique_ptr<MotionSensor>(new MotionSensor(sensor));
		error = SDL_GetError();
		return nullptr;
	}
	error = "unavailable";
	return nullptr;
}

MotionSensor::~MotionSensor() {
	SDL_CloseSensor(_sensor);
}

bool MotionSensor::read(float (&xyz)[3], std::string& error) {
	SDL_UpdateSensors();
	if (SDL_GetSensorData(_sensor, xyz, 3)) return true;
	error = SDL_GetError();
	return false;
}
}
