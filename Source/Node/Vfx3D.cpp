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

#include "Const/Header.h"

#include "Node/Vfx3D.h"

#include "Basic/Application.h"
#include "Cache/ShaderCache.h"

NS_DORA_BEGIN

namespace {

using V3 = ktm::fvec3;

struct VfxVertex {
	float x, y, z;
	float u, v;
	uint32_t abgr;
};
static_assert(sizeof(VfxVertex) == 24);

class VfxPipeline {
public:
	VfxPipeline() {
		auto vs = SharedShaderCache.load("builtin:vs_vfx3d"_slice);
		auto fs = SharedShaderCache.load("builtin:fs_vfx3d"_slice);
		if (!vs || !fs) return;
		program = bgfx::createProgram(vs->getHandle(), fs->getHandle());
		if (!bgfx::isValid(program)) return;
		viewProj = bgfx::createUniform("u_vfxViewProj", bgfx::UniformType::Mat4);
		camPos = bgfx::createUniform("u_vfxCamPos", bgfx::UniformType::Vec4);
		params = bgfx::createUniform("u_vfxParams", bgfx::UniformType::Vec4);
		layout.begin(bgfx::getRendererType())
			.add(bgfx::Attrib::Position, 3, bgfx::AttribType::Float)
			.add(bgfx::Attrib::TexCoord0, 2, bgfx::AttribType::Float)
			.add(bgfx::Attrib::Color0, 4, bgfx::AttribType::Uint8, true)
			.end();
	}

	virtual ~VfxPipeline() {
		if (bgfx::isValid(program)) bgfx::destroy(program);
		if (bgfx::isValid(viewProj)) bgfx::destroy(viewProj);
		if (bgfx::isValid(camPos)) bgfx::destroy(camPos);
		if (bgfx::isValid(params)) bgfx::destroy(params);
	}

	bgfx::VertexLayout layout;
	bgfx::ProgramHandle program = BGFX_INVALID_HANDLE;
	bgfx::UniformHandle viewProj = BGFX_INVALID_HANDLE;
	bgfx::UniformHandle camPos = BGFX_INVALID_HANDLE;
	bgfx::UniformHandle params = BGFX_INVALID_HANDLE;
	SINGLETON_REF(VfxPipeline, BGFXDora, ShaderCache);
};

struct VfxBatch {
	bgfx::TransientVertexBuffer vertices;
	bgfx::TransientIndexBuffer indices;

	bool allocate(uint32_t vertexCount, uint32_t indexCount) {
		auto& pipeline = Singleton<VfxPipeline>::shared();
		return bgfx::isValid(pipeline.program) && bgfx::isValid(pipeline.viewProj)
			&& bgfx::isValid(pipeline.camPos) && bgfx::isValid(pipeline.params)
			&& bgfx::allocTransientBuffers(&vertices, pipeline.layout, vertexCount, &indices, indexCount);
	}

	void submit(bgfx::ViewId viewId, const Matrix& viewProj, const Vec3& cameraPos, bool hdr, float shape, float intensity, bool additive) {
		auto& pipeline = Singleton<VfxPipeline>::shared();
		const float camPos[] = {cameraPos.x, cameraPos.y, cameraPos.z, 0.0f};
		const float params[] = {intensity, hdr ? 1.0f : 0.0f, shape, additive ? 1.0f : 0.0f};
		bgfx::setUniform(pipeline.viewProj, viewProj.m);
		bgfx::setUniform(pipeline.camPos, camPos);
		bgfx::setUniform(pipeline.params, params);
		bgfx::setVertexBuffer(0, &vertices);
		bgfx::setIndexBuffer(&indices);
		bgfx::setState(BGFX_STATE_WRITE_RGB | BGFX_STATE_WRITE_A | BGFX_STATE_DEPTH_TEST_LESS
			| (additive ? BGFX_STATE_BLEND_ADD : BGFX_STATE_BLEND_ALPHA));
		bgfx::submit(viewId, pipeline.program);
	}
};

bool finite(const V3& v) {
	return std::isfinite(v[0]) && std::isfinite(v[1]) && std::isfinite(v[2]);
}

float nonnegative(float x) {
	return std::isfinite(x) && x > 0.0f ? x : 0.0f;
}

V3 normalized(const V3& v, const V3& fallback) {
	const float lengthSquared = ktm::dot(v, v);
	return lengthSquared > 1e-12f && std::isfinite(lengthSquared)
		? v * (1.0f / std::sqrt(lengthSquared)) : fallback;
}

V3 perpendicular(const V3& unit) {
	const V3 axis = std::abs(unit[1]) < 0.9f ? V3{0, 1, 0} : V3{1, 0, 0};
	return normalized(ktm::cross(unit, axis), V3{1, 0, 0});
}

V3 translation(const Matrix& matrix) {
	return {matrix.m[12], matrix.m[13], matrix.m[14]};
}

V3 transformDirection(const Matrix& m, const V3& v) {
	return V3{m.m[0], m.m[1], m.m[2]} * v[0]
		+ V3{m.m[4], m.m[5], m.m[6]} * v[1]
		+ V3{m.m[8], m.m[9], m.m[10]} * v[2];
}

uint32_t interpolateColor(const Color& start, const Color& end, float t) {
	auto channel = [t](uint8_t a, uint8_t b) {
		return s_cast<uint32_t>(std::lerp(float(a), float(b), t) + 0.5f);
	};
	return channel(start.r, end.r) | (channel(start.g, end.g) << 8)
		| (channel(start.b, end.b) << 16) | (channel(start.a, end.a) << 24);
}

VfxVertex vertex(const V3& position, float u, float v, uint32_t color) {
	return {position[0], position[1], position[2], u, v, color};
}

// Both a 2-row ribbon segment and a quad use the same index pattern.
void writeQuadIndices(uint16_t* indices, uint32_t base) {
	indices[0] = s_cast<uint16_t>(base);
	indices[1] = s_cast<uint16_t>(base + 1);
	indices[2] = s_cast<uint16_t>(base + 2);
	indices[3] = s_cast<uint16_t>(base + 2);
	indices[4] = s_cast<uint16_t>(base + 1);
	indices[5] = s_cast<uint16_t>(base + 3);
}

} // namespace

Trail3D::Trail3D(uint32_t maxPoints)
	: Node3D(false)
	, _points(std::clamp(maxPoints, 2u, 32768u)) { }

Trail3D* Trail3D::create(uint32_t maxPoints) {
	auto node = Own<Trail3D>(new Trail3D(maxPoints));
	return node->init() ? node.release() : nullptr;
}

bool Trail3D::init() {
	if (!Node3D::init()) return false;
	scheduleUpdate();
	return true;
}

Trail3D::Point& Trail3D::point(uint32_t index) {
	index += _first;
	return _points[index < _points.size() ? index : index - _points.size()];
}

void Trail3D::clear() {
	_first = _count = 0;
}

void Trail3D::addPoint(const Vec3& worldPos) {
	if (!finite(worldPos.ktm())) return;
	if (_count == _points.size()) {
		if (++_first == _points.size()) _first = 0;
		--_count;
	}
	point(_count++) = {worldPos, 0.0f};
	_samplePosition = worldPos;
}

bool Trail3D::update(double deltaTime) {
	const float dt = nonnegative(s_cast<float>(deltaTime));
	for (uint32_t i = 0; i < _count; ++i) point(i).age += dt;
	while (_count > 0 && point(0).age >= _lifetime) {
		if (++_first == _points.size()) _first = 0;
		--_count;
	}
	if (_emitting && isVisible() && _lifetime > 0.0f) {
		const auto current = translation(getWorldMatrix());
		if (finite(current)) {
			const auto distance = current - _samplePosition.ktm();
			const float distanceSquared = ktm::dot(distance, distance);
			if (!_count || (distanceSquared > 0.0f && distanceSquared >= _minDistance * _minDistance)) {
				// Commit the previous sample at its anchor. The newest sample
				// remains a live head without moving the sampling threshold.
				if (_count) point(_count - 1).position = _samplePosition;
				addPoint(Vec3::from(current));
			} else {
				point(_count - 1).position = Vec3::from(current);
			}
		}
	}
	return false;
}

void Trail3D::renderVfx(bgfx::ViewId viewId, const Matrix& viewProj, const Vec3& cameraPos, bool hdrOutput) {
	if (_count < 2 || _lifetime <= 0.0f || _emissiveIntensity <= 0.0f) return;
	const uint32_t headIndex = _count - 1;
	V3 head = point(headIndex).position.ktm();
	if (_emitting && isVisible()) {
		// The emitter may have moved after update. Keep this correction local to rendering.
		const auto liveHead = translation(getWorldMatrix());
		if (finite(liveHead)) head = liveHead;
	}
	VfxBatch batch;
	if (!batch.allocate(2 * _count, 6 * (_count - 1))) return;
	auto* vertices = r_cast<VfxVertex*>(batch.vertices.data);
	auto* indices = r_cast<uint16_t*>(batch.indices.data);
	V3 previousSide{0, 0, 0};
	for (uint32_t i = 0; i < _count; ++i) {
		const auto& current = point(i);
		const V3& pos = i == headIndex ? head : current.position.ktm();
		const V3& prev = point(i > 0 ? i - 1 : i).position.ktm();
		const V3& next = i + 1 >= headIndex ? head : point(i + 1).position.ktm();
		V3 tangent = normalized(next - prev, V3{0, 0, 0});
		if (ktm::dot(tangent, tangent) == 0.0f) tangent = normalized(next - pos, V3{0, 0, -1});
		const V3 toEye = normalized(cameraPos.ktm() - pos, V3{0, 0, 0});
		const auto cross = ktm::cross(tangent, toEye);
		const float crossSquared = ktm::dot(cross, cross);
		V3 side = crossSquared > 1e-12f ? cross * (1.0f / std::sqrt(crossSquared))
			: i > 0 ? normalized(previousSide - tangent * ktm::dot(previousSide, tangent), perpendicular(tangent))
					: perpendicular(tangent);
		if (i > 0 && ktm::dot(side, previousSide) < 0.0f) side = -side;
		previousSide = side;
		const float t = std::clamp(current.age / _lifetime, 0.0f, 1.0f);
		const V3 edge = side * (0.5f * std::lerp(_width, _endWidth, t));
		const uint32_t color = interpolateColor(_color, _endColor, t);
		vertices[2 * i] = vertex(pos - edge, t, 0.0f, color);
		vertices[2 * i + 1] = vertex(pos + edge, t, 1.0f, color);
		if (i + 1 < _count) writeQuadIndices(indices + i * 6, i * 2);
	}
	batch.submit(viewId, viewProj, cameraPos, hdrOutput, 1.0f, _emissiveIntensity, _additive);
}

Particle3D::Particle3D(uint32_t maxParticles)
	: Node3D(false)
	, _maxParticles(std::clamp(maxParticles, 1u, 16384u)) {
	_particles.reserve(_maxParticles);
}

Particle3D* Particle3D::create(uint32_t maxParticles) {
	auto node = Own<Particle3D>(new Particle3D(maxParticles));
	return node->init() ? node.release() : nullptr;
}

bool Particle3D::init() {
	if (!Node3D::init()) return false;
	const auto handle = getHandle();
	_rng = (s_cast<uint32_t>(handle ^ (handle >> 32)) * 0x9e3779b9u) | 1u;
	scheduleUpdate();
	return true;
}

float Particle3D::randomSigned() {
	_rng ^= _rng << 13;
	_rng ^= _rng >> 17;
	_rng ^= _rng << 5;
	return float(_rng >> 8) * (1.0f / 8388608.0f) - 1.0f;
}

void Particle3D::clear() {
	_particles.clear();
	_emissionRemainder = 0.0;
}

void Particle3D::emit(uint32_t count) {
	const auto& emitter = getWorldMatrix();
	spawn(emitter, _worldSpace ? translation(emitter) : V3{0, 0, 0}, count);
}

void Particle3D::emitAt(const Vec3& worldPos, uint32_t count) {
	if (!finite(worldPos.ktm())) return;
	const Vec3 origin = _worldSpace ? worldPos : convertToNodeSpace(worldPos);
	spawn(getWorldMatrix(), origin.ktm(), count);
}

void Particle3D::spawn(const Matrix& emitter, const V3& origin, uint32_t count) {
	count = std::min(count, _maxParticles - s_cast<uint32_t>(_particles.size()));
	if (!count || _lifetime <= 0.0f || !finite(origin)) return;
	for (uint32_t i = 0; i < count; ++i) {
		V3 offset = V3{randomSigned(), randomSigned(), randomSigned()} * _spawnBox.ktm() * 0.5f;
		V3 velocity = _velocity.ktm() + V3{randomSigned(), randomSigned(), randomSigned()} * _velocityVariance.ktm();
		if (_worldSpace) {
			offset = transformDirection(emitter, offset);
			velocity = transformDirection(emitter, velocity);
		}
		const auto pos = origin + offset;
		if (!finite(pos) || !finite(velocity)) continue;
		const float lifetime = std::max(0.001f, _lifetime + _lifetimeVariance * randomSigned());
		_particles.push_back({pos, velocity, 0.0f, lifetime});
	}
}

bool Particle3D::update(double deltaTime) {
	const float dt = nonnegative(s_cast<float>(deltaTime));
	const V3 gravity = _gravity.ktm();
	const V3 gravityStep = gravity * dt;
	for (size_t i = 0; i < _particles.size();) {
		auto& p = _particles[i];
		p.age += dt;
		if (p.age >= p.lifetime) {
			p = _particles.back();
			_particles.pop_back();
			continue;
		}
		p.position += (p.velocity + gravityStep * 0.5f) * dt;
		p.velocity += gravityStep;
		++i;
	}
	if (_emitting && isVisible() && _rate > 0.0f) {
		const double wanted = _emissionRemainder + double(_rate) * dt;
		const double whole = std::floor(wanted);
		_emissionRemainder = wanted - whole;
		const auto count = s_cast<uint32_t>(std::min(whole, double(_maxParticles - _particles.size())));
		if (count) emit(count);
	}
	return false;
}

void Particle3D::renderVfx(bgfx::ViewId viewId, const Matrix& viewProj, const Vec3& cameraPos, bool hdrOutput) {
	if (_particles.empty() || _emissiveIntensity <= 0.0f) return;
	VfxBatch batch;
	const uint32_t count = s_cast<uint32_t>(_particles.size());
	if (!batch.allocate(4 * count, 6 * count)) return;
	auto* vertices = r_cast<VfxVertex*>(batch.vertices.data);
	auto* indices = r_cast<uint16_t*>(batch.indices.data);
	const V3 eye = cameraPos.ktm();
	const V3 cameraUp = normalized(V3{viewProj.m[1], viewProj.m[5], viewProj.m[9]}, V3{0, 1, 0});
	const V3 cameraRight = normalized(V3{-viewProj.m[0], -viewProj.m[4], -viewProj.m[8]}, V3{1, 0, 0});
	const auto& emitter = getWorldMatrix();
	const V3 origin = translation(emitter);
	const V3 forward = normalized(V3{-emitter.m[8], -emitter.m[9], -emitter.m[10]}, V3{0, 0, -1});
	for (uint32_t i = 0; i < count; ++i) {
		const auto& p = _particles[i];
		const float t = std::clamp(p.age / p.lifetime, 0.0f, 1.0f);
		const float size = std::lerp(_startSize, _endSize, t);
		const uint32_t color = interpolateColor(_startColor, _endColor, t);
		const V3 pos = _worldSpace ? p.position : origin + transformDirection(emitter, p.position);
		const V3 toEye = normalized(eye - pos, V3{0, 0, 1});
		V3 across;
		V3 along;
		if (_shape == Orb) {
			across = normalized(ktm::cross(cameraUp, toEye), cameraRight);
			along = normalized(ktm::cross(toEye, across), cameraUp);
			across *= size * 0.5f;
			along *= size * 0.5f;
		} else {
			const V3 velocity = _worldSpace ? p.velocity : transformDirection(emitter, p.velocity);
			const V3 dir = normalized(velocity, forward);
			if (_shape == Streak) {
				const float speed = std::sqrt(ktm::dot(velocity, velocity));
				const float length = std::max(size, _streakLength * (0.35f + 0.025f * speed));
				across = normalized(ktm::cross(dir, toEye), perpendicular(dir)) * (size * 0.5f);
				along = dir * (length * 0.5f);
			} else {
				const V3 right = perpendicular(dir);
				across = right * (size * 0.5f);
				along = ktm::cross(dir, right) * (size * 0.5f);
			}
		}
		const uint32_t j = i * 4;
		vertices[j] = vertex(pos - along - across, 0, 0, color);
		vertices[j + 1] = vertex(pos - along + across, 0, 1, color);
		vertices[j + 2] = vertex(pos + along - across, 1, 0, color);
		vertices[j + 3] = vertex(pos + along + across, 1, 1, color);
		writeQuadIndices(indices + i * 6, j);
	}
	const float mode = _shape == Streak ? 3.0f : float(_shape);
	batch.submit(viewId, viewProj, cameraPos, hdrOutput, mode, _emissiveIntensity, _additive);
}

float Trail3D::getWidth() const noexcept {
	return _width;
}

void Trail3D::setWidth(float value) {
	_width = nonnegative(value);
}

float Trail3D::getEndWidth() const noexcept {
	return _endWidth;
}

void Trail3D::setEndWidth(float value) {
	_endWidth = nonnegative(value);
}

float Trail3D::getLifetime() const noexcept {
	return _lifetime;
}

void Trail3D::setLifetime(float value) {
	_lifetime = nonnegative(value);
}

float Trail3D::getMinDistance() const noexcept {
	return _minDistance;
}

void Trail3D::setMinDistance(float value) {
	_minDistance = nonnegative(value);
}

const Dora::Color& Trail3D::getColor() const noexcept {
	return _color;
}

void Trail3D::setColor(const Dora::Color& value) {
	_color = value;
}

const Color& Trail3D::getEndColor() const noexcept {
	return _endColor;
}

void Trail3D::setEndColor(const Color& value) {
	_endColor = value;
}

float Trail3D::getEmissiveIntensity() const noexcept {
	return _emissiveIntensity;
}

void Trail3D::setEmissiveIntensity(float value) {
	_emissiveIntensity = nonnegative(value);
}

bool Trail3D::isEmitting() const noexcept {
	return _emitting;
}

void Trail3D::setEmitting(bool value) {
	_emitting = value;
}

bool Trail3D::isAdditive() const noexcept {
	return _additive;
}

void Trail3D::setAdditive(bool value) {
	_additive = value;
}

bool Particle3D::isEmitting() const noexcept {
	return _emitting;
}

void Particle3D::setEmitting(bool value) {
	_emitting = value;
}

float Particle3D::getRate() const noexcept {
	return _rate;
}

void Particle3D::setRate(float value) {
	_rate = nonnegative(value);
}

float Particle3D::getLifetime() const noexcept {
	return _lifetime;
}

void Particle3D::setLifetime(float value) {
	_lifetime = nonnegative(value);
}

float Particle3D::getLifetimeVariance() const noexcept {
	return _lifetimeVariance;
}

void Particle3D::setLifetimeVariance(float value) {
	_lifetimeVariance = nonnegative(value);
}

float Particle3D::getStartSize() const noexcept {
	return _startSize;
}

void Particle3D::setStartSize(float value) {
	_startSize = nonnegative(value);
}

float Particle3D::getEndSize() const noexcept {
	return _endSize;
}

void Particle3D::setEndSize(float value) {
	_endSize = nonnegative(value);
}

float Particle3D::getStreakLength() const noexcept {
	return _streakLength;
}

void Particle3D::setStreakLength(float value) {
	_streakLength = nonnegative(value);
}

uint8_t Particle3D::getShape() const noexcept {
	return _shape;
}

void Particle3D::setShape(uint8_t value) {
	_shape = value <= Ring ? value : Orb;
}

const Color& Particle3D::getStartColor() const noexcept {
	return _startColor;
}

void Particle3D::setStartColor(const Color& value) {
	_startColor = value;
}

const Color& Particle3D::getEndColor() const noexcept {
	return _endColor;
}

void Particle3D::setEndColor(const Color& value) {
	_endColor = value;
}

float Particle3D::getEmissiveIntensity() const noexcept {
	return _emissiveIntensity;
}

void Particle3D::setEmissiveIntensity(float value) {
	_emissiveIntensity = nonnegative(value);
}

bool Particle3D::isAdditive() const noexcept {
	return _additive;
}

void Particle3D::setAdditive(bool value) {
	_additive = value;
}

bool Particle3D::isWorldSpace() const noexcept {
	return _worldSpace;
}

void Particle3D::setWorldSpace(bool value) {
	if (_worldSpace != value) clear();
	_worldSpace = value;
}

const Vec3& Particle3D::getGravity() const noexcept {
	return _gravity;
}

void Particle3D::setGravity(const Vec3& value) {
	_gravity = finite(value.ktm()) ? value : Vec3{};
}

const Vec3& Particle3D::getVelocity() const noexcept {
	return _velocity;
}

void Particle3D::setVelocity(const Vec3& value) {
	_velocity = finite(value.ktm()) ? value : Vec3{};
}

const Vec3& Particle3D::getVelocityVariance() const noexcept {
	return _velocityVariance;
}

void Particle3D::setVelocityVariance(const Vec3& value) {
	_velocityVariance = finite(value.ktm()) ? value : Vec3{};
}

const Vec3& Particle3D::getSpawnBox() const noexcept {
	return _spawnBox;
}

void Particle3D::setSpawnBox(const Vec3& value) {
	_spawnBox = finite(value.ktm()) ? value : Vec3{};
}

NS_DORA_END
