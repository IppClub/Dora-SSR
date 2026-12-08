/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"

#include "Animation/Tween3D.h"

#include "Basic/Director.h"
#include "Node/Model3D.h"
#include "Render/Camera3D.h"

NS_DORA_BEGIN

namespace {
float interpolate(float start, float end, float t) {
	return std::lerp(start, end, t);
}

Vec3 interpolate(const Vec3& start, const Vec3& end, float t) {
	return {interpolate(start.x, end.x, t), interpolate(start.y, end.y, t), interpolate(start.z, end.z, t)};
}

float angleDelta(float start, float end) {
	return std::remainder(end - start, 360.0f);
}

template <class Target, class Read, class Write>
auto propertyTween(Target* target, Read read, Write write) {
	return [weak = WRef<Target>(target), read, write]() -> std::function<void(float)> {
		if (auto object = weak.get()) {
			return [weak, start = std::invoke(read, object), write](float t) {
				if (Ref<Target> live{weak.get()}; live) write(live.get(), start, t);
			};
		}
		return {};
	};
}

uint8_t colorChannel(uint8_t start, uint8_t end, float t) {
	return s_cast<uint8_t>(std::lround(std::clamp(interpolate(float(start), float(end), t), 0.0f, 255.0f)));
}
} // namespace

Tween3D::Item::Item(Tween3D* tween)
	: ScheduledItem(tween) { }

bool Tween3D::Item::update(double deltaTime) {
	return s_cast<Tween3D*>(target)->update(deltaTime);
}

Tween3D::Tween3D()
	: _item(this) { }

Tween3D* Tween3D::create() {
	return Object::createNotNull<Tween3D>();
}

bool Tween3D::init() {
	if (!Object::init()) return false;
	_scheduler = SharedDirector.getScheduler();
	_scheduler->schedule(&_item);
	return true;
}

Tween3D* Tween3D::append(float duration, Ease::Enum easing, Begin begin) {
	if (!_running || _started) return this;
	if (!_parallel || _groups.empty()) _groups.emplace_back();
	auto& group = _groups.back();
	const auto seconds = std::isfinite(duration) ? std::max(duration, 0.0f) : 0.0f;
	group.duration = std::max(group.duration, double(seconds));
	if (easing < Ease::Linear || easing > Ease::OutInBounce) easing = Ease::Linear;
	group.steps.push_back({seconds, easing, std::move(begin), {}});
	return this;
}

Tween3D* Tween3D::delay(float seconds) {
	return append(seconds, Ease::Linear, {});
}

Tween3D* Tween3D::toPosition(NotNull<Node3D, 1> target, const Vec3& endPos, float duration, Ease::Enum easing) {
	return append(duration, easing, propertyTween(target.get(), &Node3D::getPosition,
		[endPos](Node3D* node, const Vec3& start, float t) { node->setPosition(interpolate(start, endPos, t)); }));
}

Tween3D* Tween3D::toAngles(NotNull<Node3D, 1> target, const Vec3& endAngles, float duration, Ease::Enum easing) {
	return append(duration, easing, propertyTween(target.get(), &Node3D::getAngles,
		[endAngles](Node3D* node, const Vec3& start, float t) {
			node->setAngles(t == 1.0f ? endAngles : Vec3{
				start.x + angleDelta(start.x, endAngles.x) * t,
				start.y + angleDelta(start.y, endAngles.y) * t,
				start.z + angleDelta(start.z, endAngles.z) * t});
		}));
}

Tween3D* Tween3D::toScale(NotNull<Node3D, 1> target, const Vec3& endScale, float duration, Ease::Enum easing) {
	return append(duration, easing, propertyTween(target.get(), &Node3D::getScale,
		[endScale](Node3D* node, const Vec3& start, float t) { node->setScale(interpolate(start, endScale, t)); }));
}

Tween3D* Tween3D::toCameraLookAt(NotNull<Camera3D, 1> camera, const Vec3& endPos, const Vec3& endTarget, float duration, Ease::Enum easing) {
	return append(duration, easing, propertyTween(camera.get(),
		[](Camera3D* c) { return std::pair{c->getPosition(), c->getTarget()}; },
		[endPos, endTarget](Camera3D* c, const auto& start, float t) {
			c->lookAt(interpolate(start.first, endPos, t), interpolate(start.second, endTarget, t), c->getUp());
		}));
}

Tween3D* Tween3D::toBaseColor(NotNull<Material3D, 1> material, Color endColor, float duration, Ease::Enum easing) {
	return append(duration, easing, propertyTween(material.get(), &Material3D::getBaseColor,
		[endColor](Material3D* m, Color start, float t) {
			m->setBaseColor(Color{colorChannel(start.r, endColor.r, t), colorChannel(start.g, endColor.g, t),
				colorChannel(start.b, endColor.b, t), colorChannel(start.a, endColor.a, t)});
		}));
}

Tween3D* Tween3D::toEmissive(NotNull<Material3D, 1> material, Color3 endColor, float endIntensity, float duration, Ease::Enum easing) {
	return append(duration, easing, propertyTween(material.get(),
		[](Material3D* m) { return std::pair{m->getEmissive(), m->getEmissiveIntensity()}; },
		[endColor, endIntensity](Material3D* m, const auto& start, float t) {
			m->setEmissive(Color3{colorChannel(start.first.r, endColor.r, t), colorChannel(start.first.g, endColor.g, t),
				colorChannel(start.first.b, endColor.b, t)});
			m->setEmissiveIntensity(interpolate(start.second, endIntensity, t));
		}));
}

Tween3D* Tween3D::toMorphWeight(NotNull<Model3D, 1> model, String targetName, float endWeight, float duration, Ease::Enum easing) {
	const auto name = targetName.toString();
	return append(duration, easing, propertyTween(model.get(),
		[name](Model3D* m) { return m->getMorphWeight(name); },
		[name, endWeight](Model3D* m, float start, float t) { m->setMorphWeight(name, interpolate(start, endWeight, t)); }));
}

Tween3D* Tween3D::toNumber(float start, float stop, float duration, const std::function<void(float)>& updater, Ease::Enum easing) {
	return append(duration, easing, [start, stop, updater] {
		return [start, stop, updater](float t) { if (updater) updater(interpolate(start, stop, t)); };
	});
}

Tween3D* Tween3D::call(const std::function<void()>& callback) {
	return append(0.0f, Ease::Linear, [callback] { return [callback](float) { if (callback) callback(); }; });
}

Tween3D* Tween3D::parallel() {
	_parallel = true;
	return this;
}

Tween3D* Tween3D::chain() {
	_parallel = false;
	return this;
}

Tween3D* Tween3D::setLoops(int32_t count) {
	_loops = count;
	return this;
}

void Tween3D::setSpeed(float speed) {
	_speed = std::isfinite(speed) ? std::max(0.0f, speed) : 0.0f;
}

float Tween3D::getSpeed() const noexcept { return _speed; }
bool Tween3D::isRunning() const noexcept { return _running && _item.iter.has_value(); }
bool Tween3D::isPaused() const noexcept { return isRunning() && _paused; }
void Tween3D::pause() { _paused = true; }
void Tween3D::resume() { _paused = false; }

void Tween3D::kill() {
	Ref<Tween3D> self(this);
	_running = false;
	if (_scheduler) _scheduler->unschedule(&_item);
	_groups.clear();
	_finished.clear();
}

void Tween3D::onFinished(const std::function<void()>& handler) {
	if (handler && isRunning()) _finished.push_back(handler);
}

bool Tween3D::update(double deltaTime) {
	Ref<Tween3D> self(this);
	if (!isRunning()) return true;
	if (_paused || _speed == 0.0f) return false;
	_started = true;
	double remaining = std::max(0.0, deltaTime) * _speed;
	const double initialDelta = remaining;
	while (!_groups.empty()) {
		auto& group = _groups[_group];
		if (!_beganGroup) {
			// Capture every start before any step in this group writes.
			for (auto& step : group.steps) {
				if (step.begin) {
					auto apply = step.begin();
					if (apply) step.apply = std::make_shared<Apply>(std::move(apply));
				}
			}
			_beganGroup = true;
		}
		const auto spent = std::min(remaining, group.duration - _elapsed);
		_elapsed += spent;
		remaining -= spent;
		for (auto& step : group.steps) {
			auto apply = step.apply;
			if (!apply) continue;
			const auto done = _elapsed >= step.duration;
			if (done) step.apply.reset();
			(*apply)(done ? 1.0f : Ease::func(step.easing, s_cast<float>(_elapsed / step.duration)));
			if (!isRunning()) return true;
		}
		if (_elapsed < group.duration) return false;
		_elapsed = 0.0;
		_beganGroup = false;
		if (++_group == _groups.size()) {
			if (_loops >= 0 && _repeats >= _loops) break;
			if (_loops >= 0) ++_repeats;
			_group = 0;
			// At most one zero-time cycle per tick, including infinite loops.
			if (remaining == initialDelta || remaining == 0.0) return false;
		}
		if (_paused) return false;
	}
	auto finished = std::move(_finished);
	kill();
	for (const auto& handler : finished) handler();
	return true;
}

NS_DORA_END
