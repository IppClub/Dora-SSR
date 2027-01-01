/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#pragma once

#include "Support/Geometry.h"
#include "Support/Value.h"
#include <map>

union SDL_Event;

NS_DORA_BEGIN

class TouchHandler : public std::enable_shared_from_this<TouchHandler> {
public:
	PROPERTY_BOOL(SwallowTouches);
	PROPERTY_BOOL(SwallowMouseWheel);
	TouchHandler();
	inline std::weak_ptr<TouchHandler> ref() {
		return shared_from_this();
	}
	virtual ~TouchHandler();
	virtual bool handle(const SDL_Event& event) = 0;

protected:
	struct Gesture {
		Vec2 center;
		uint16_t numFingers;
		float deltaDist;
		float deltaAngle;
	};
	virtual bool gesture(const Gesture&) { return false; }

private:
	friend class TouchDispatcher;
	bool _swallowTouches;
	bool _swallowMouseWheel;
};

class Node;

class Touch : public Object {
public:
	enum {
		FromMouse = 1,
		FromTouch = 1 << 1,
		FromMouseAndTouch = FromMouse | FromTouch,
	};
	PROPERTY_BOOL(Enabled);
	PROPERTY_READONLY_BOOL(First);
	PROPERTY_READONLY(int, Id);
	PROPERTY_READONLY(Vec2, Delta);
	PROPERTY_READONLY_CREF(Vec2, Location);
	PROPERTY_READONLY_CREF(Vec2, PreLocation);
	PROPERTY_READONLY_CREF(Vec2, ViewLocation);
	PROPERTY_READONLY_CREF(Vec2, ViewPreLocation);
	PROPERTY_READONLY_CREF(Vec2, WorldLocation);
	PROPERTY_READONLY_CREF(Vec2, WorldPreLocation);
	PROPERTY_READONLY_CLASS(uint32_t, Source);
	bool isFromMouse() const noexcept;
	int getMouseButton() const noexcept;
	int getClickCount() const noexcept;
	CREATE_FUNC_NOT_NULL(Touch);

protected:
	Touch(int id);

private:
	Flag _flags;
	int _id;
	Vec2 _location;
	Vec2 _preLocation;
	Vec2 _viewLocation;
	Vec2 _viewPreLocation;
	Vec2 _worldLocation;
	Vec2 _worldPreLocation;
	bool _fromMouse;
	int _mouseButton;
	int _clickCount;
	enum {
		Enabled = 1,
		Selected = 1 << 1,
		IsFirst = 1 << 2,
	};
	static uint32_t _source;
	friend class NodeTouchHandler;
	DORA_TYPE_OVERRIDE(Touch);
};

class NodeTouchHandler : public TouchHandler {
public:
	NodeTouchHandler(Node* target);
	virtual bool handle(const SDL_Event& event) override;

protected:
	// Finger IDs are scoped to a touch device. SDL reserves device 0, so
	// use it for mouse input, keeping even full-width SDL finger IDs intact.
	using TouchKey = std::pair<uint64_t, uint64_t>;
	bool isTargetActive() const;
	void clearTouches();
	Ref<Touch> filterTap(const SDL_Event& event, TouchKey key);
	bool finishTap(const SDL_Event& event, TouchKey key);
	bool moveTap(const SDL_Event& event, Touch* touch);
	Touch* alloc(TouchKey key);
	Touch* get(TouchKey key);
	void collect(TouchKey key);
	Vec2 getViewPos(const SDL_Event& event);
	Vec2 getPos(const SDL_Event& event);
	Vec2 getPos(const Vec3& winPos);
	bool up(const SDL_Event& event);
	bool down(const SDL_Event& event);
	bool move(const SDL_Event& event);
	void mouseMove(const SDL_Event& event);
	bool wheel(const SDL_Event& event);
	bool gesture(const Gesture& event) override;

private:
	WRef<Node> _target;
	Ref<Touch> _mouseMoveTouch;
	std::stack<int> _availableTouchIds;
	std::map<TouchKey, Ref<Touch>> _touchMap;
};

class UITouchHandler : public TouchHandler {
public:
	PROPERTY_BOOL(TouchSwallowed);
	PROPERTY_BOOL(WheelSwallowed);
	PROPERTY_READONLY(Vec2, MouseWheel);
	PROPERTY_READONLY_CREF(Vec2, MousePos);
	PROPERTY_READONLY_CREF(Vec2, MouseDelta);
	PROPERTY_READONLY_BOOL(LeftButtonPressed);
	PROPERTY_READONLY_BOOL(RightButtonPressed);
	PROPERTY_READONLY_BOOL(MiddleButtonPressed);
	UITouchHandler();
	virtual ~UITouchHandler();
	void clear();
	virtual bool handle(const SDL_Event& event) override;
	void handleEvent(const SDL_Event& event);

private:
	bool _touchSwallowed;
	bool _wheelSwallowed;
	bool _leftButtonPressed;
	bool _middleButtonPressed;
	bool _rightButtonPressed;
	Vec2 _mouseWheel;
	Vec2 _mousePos;
	Vec2 _mouseDelta;
};

class TouchDispatcher : public NonCopyable {
public:
	static constexpr uint64_t PreviewDevice = static_cast<uint64_t>(-3);
	void add(const SDL_Event& event);
	void add(const std::weak_ptr<TouchHandler>& handler);
	bool hasEvents();
	void dispatch(const std::function<bool()>& active = {});
	void clearHandlers();
	void clearEvents();

protected:
	TouchDispatcher() { }

private:
	friend class Director;
	std::vector<std::weak_ptr<TouchHandler>> _handlers;
	std::list<std::any> _events;
	std::unordered_map<uint64_t, std::unordered_map<uint64_t, Vec2>> _fingers;
	SINGLETON_REF(TouchDispatcher, Director);
};

#define SharedTouchDispatcher \
	Dora::Singleton<Dora::TouchDispatcher>::shared()

NS_DORA_END
