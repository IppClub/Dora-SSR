#pragma once
#include <memory>
#include <string>
struct SDL_Sensor;
namespace Dora {
class MotionSensor {
public:
	enum class Kind { Accelerometer, Gyroscope };
	static std::unique_ptr<MotionSensor> open(Kind kind, std::string& error);
	~MotionSensor();
	MotionSensor(const MotionSensor&) = delete;
	MotionSensor& operator=(const MotionSensor&) = delete;
	bool read(float (&xyz)[3], std::string& error);
private:
	explicit MotionSensor(SDL_Sensor* sensor) : _sensor(sensor) { }
	SDL_Sensor* _sensor;
};
}
