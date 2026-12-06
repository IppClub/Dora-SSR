/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE. */

#pragma once

#include "Node/Node3D.h"

NS_DORA_BEGIN

class Trail3D : public Node3D {
public:
	PROPERTY(float, Width);
	PROPERTY(float, EndWidth);
	PROPERTY(float, Lifetime);
	PROPERTY(float, MinDistance);
	PROPERTY_CREF(Dora::Color, Color);
	PROPERTY_CREF(Color, EndColor);
	PROPERTY(float, EmissiveIntensity);
	PROPERTY_BOOL(Emitting);
	PROPERTY_BOOL(Additive);

	static Trail3D* create(uint32_t maxPoints = 64);
	virtual bool init() override;
	virtual bool update(double deltaTime) override;
	void clear();
	void addPoint(const Vec3& worldPos);

	void renderVfx(bgfx::ViewId viewId, const Matrix& viewProj, const Vec3& cameraPos, bool hdrOutput);

private:
	explicit Trail3D(uint32_t maxPoints);

	struct Point {
		Vec3 position;
		float age;
	};
	Point& point(uint32_t index);
	std::vector<Point> _points;
	uint32_t _first = 0;
	uint32_t _count = 0;
	Vec3 _samplePosition{};
	float _width = 0.35f;
	float _endWidth = 0.02f;
	float _lifetime = 0.45f;
	float _minDistance = 0.15f;
	Dora::Color _color = Color::White;
	Color _endColor = Color(0x00ffffff);
	float _emissiveIntensity = 2.5f;
	bool _emitting = true;
	bool _additive = true;
	DORA_TYPE_OVERRIDE(Trail3D);
};

class Particle3D : public Node3D {
public:
	static constexpr uint8_t Orb = 0;
	static constexpr uint8_t Streak = 1;
	static constexpr uint8_t Ring = 2;

	PROPERTY_BOOL(Emitting);
	PROPERTY(float, Rate);
	PROPERTY(float, Lifetime);
	PROPERTY(float, LifetimeVariance);
	PROPERTY(float, StartSize);
	PROPERTY(float, EndSize);
	PROPERTY(float, StreakLength);
	PROPERTY(uint8_t, Shape);
	PROPERTY_CREF(Color, StartColor);
	PROPERTY_CREF(Color, EndColor);
	PROPERTY(float, EmissiveIntensity);
	PROPERTY_BOOL(Additive);
	PROPERTY_BOOL(WorldSpace);
	PROPERTY_CREF(Vec3, Gravity);
	PROPERTY_CREF(Vec3, Velocity);
	PROPERTY_CREF(Vec3, VelocityVariance);
	PROPERTY_CREF(Vec3, SpawnBox);

	static Particle3D* create(uint32_t maxParticles = 256);
	virtual bool init() override;
	virtual bool update(double deltaTime) override;
	void clear();
	void emit(uint32_t count);
	void emitAt(const Vec3& worldPos, uint32_t count);

	void renderVfx(bgfx::ViewId viewId, const Matrix& viewProj, const Vec3& cameraPos, bool hdrOutput);

private:
	explicit Particle3D(uint32_t maxParticles);

	struct Particle {
		ktm::fvec3 position;
		ktm::fvec3 velocity;
		float age;
		float lifetime;
	};
	void spawn(const Matrix& emitter, const ktm::fvec3& origin, uint32_t count);
	float randomSigned();
	std::vector<Particle> _particles;
	uint32_t _maxParticles;
	uint32_t _rng = 1;
	double _emissionRemainder = 0.0;
	bool _emitting = true;
	float _rate = 60.0f;
	float _lifetime = 0.6f;
	float _lifetimeVariance = 0.15f;
	float _startSize = 0.25f;
	float _endSize = 0.02f;
	float _streakLength = 1.2f;
	uint8_t _shape = Orb;
	Color _startColor = Color::White;
	Color _endColor = Color(0x00ffffff);
	float _emissiveIntensity = 2.0f;
	bool _additive = true;
	bool _worldSpace = true;
	Vec3 _gravity{};
	Vec3 _velocity{};
	Vec3 _velocityVariance{1, 1, 1};
	Vec3 _spawnBox{};
	DORA_TYPE_OVERRIDE(Particle3D);
};

NS_DORA_END
