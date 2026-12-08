/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#pragma once

#include "Animation/Action.h"
#include "Basic/Scheduler.h"

NS_DORA_BEGIN

class Node3D;
class Camera3D;
class Material3D;
class Model3D;

class Tween3D : public Object {
public:
	static Tween3D* create();
	PROPERTY(float, Speed);
	PROPERTY_READONLY_BOOL(Running);
	PROPERTY_READONLY_BOOL(Paused);

	Tween3D* delay(float seconds);
	Tween3D* toPosition(NotNull<Node3D, 1> target, const Vec3& endPos, float duration, Ease::Enum easing = Ease::Linear);
	Tween3D* toAngles(NotNull<Node3D, 1> target, const Vec3& endAngles, float duration, Ease::Enum easing = Ease::Linear);
	Tween3D* toScale(NotNull<Node3D, 1> target, const Vec3& endScale, float duration, Ease::Enum easing = Ease::Linear);
	Tween3D* toCameraLookAt(NotNull<Camera3D, 1> camera, const Vec3& endPos, const Vec3& endTarget, float duration, Ease::Enum easing = Ease::Linear);
	Tween3D* toBaseColor(NotNull<Material3D, 1> material, Color endColor, float duration, Ease::Enum easing = Ease::Linear);
	Tween3D* toEmissive(NotNull<Material3D, 1> material, Color3 endColor, float endIntensity, float duration, Ease::Enum easing = Ease::Linear);
	Tween3D* toMorphWeight(NotNull<Model3D, 1> model, String targetName, float endWeight, float duration, Ease::Enum easing = Ease::Linear);
	Tween3D* toNumber(float start, float stop, float duration, const std::function<void(float)>& updater, Ease::Enum easing = Ease::Linear);
	Tween3D* call(const std::function<void()>& callback);
	Tween3D* parallel();
	Tween3D* chain();
	Tween3D* setLoops(int32_t count);
	void pause();
	void resume();
	void kill();
	void onFinished(const std::function<void()>& handler);

private:
	bool update(double deltaTime);
	friend class Object;
	Tween3D();
	bool init() override;

	using Apply = std::function<void(float)>;
	using Begin = std::function<Apply()>;
	struct Step {
		double duration;
		Ease::Enum easing;
		Begin begin;
		std::shared_ptr<Apply> apply;
	};
	struct Group {
		double duration = 0.0;
		std::vector<Step> steps;
	};
	Tween3D* append(float duration, Ease::Enum easing, Begin begin);

	struct Item : ScheduledItem {
		explicit Item(Tween3D* tween);
		bool update(double deltaTime) override;
	};
	Item _item;
	WRef<Scheduler> _scheduler;
	std::vector<Group> _groups;
	std::vector<std::function<void()>> _finished;
	float _speed = 1.0f;
	int32_t _loops = 0;
	int32_t _repeats = 0;
	size_t _group = 0;
	double _elapsed = 0.0;
	bool _running = true;
	bool _paused = false;
	bool _parallel = false;
	bool _started = false;
	bool _beganGroup = false;
	DORA_TYPE_OVERRIDE(Tween3D);
};

NS_DORA_END
