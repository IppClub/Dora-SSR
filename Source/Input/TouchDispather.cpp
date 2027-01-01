/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"

#include "Input/TouchDispather.h"

#include "Basic/Application.h"
#include "Basic/Director.h"
#include "Node/Node.h"
#include "Render/View.h"

#include "SDL.h"

NS_DORA_BEGIN

static bool isSyntheticMouseTouch(const SDL_Event& event) {
	const uint32_t source = Touch::getSource();
	return (source & Touch::FromMouseAndTouch) == Touch::FromMouseAndTouch
		&& event.tfinger.touchID == SDL_MOUSE_TOUCHID;
}

/* Touch */

// X11 can deliver mouse buttons without synthetic finger events. Accept both
// native sources and filter SDL's synthetic counterparts in NodeTouchHandler.
uint32_t Touch::_source =
#if BX_PLATFORM_EMSCRIPTEN || BX_PLATFORM_LINUX
	Touch::FromMouseAndTouch;
#elif BX_PLATFORM_OSX
	Touch::FromMouse;
#else
	Touch::FromTouch;
#endif

Touch::Touch(int id)
	: _location{Vec2::zero}
	, _preLocation{Vec2::zero}
	, _viewLocation{Vec2::zero}
	, _viewPreLocation{Vec2::zero}
	, _worldLocation{Vec2::zero}
	, _worldPreLocation{Vec2::zero}
	, _flags(Touch::Enabled)
	, _id(id)
	, _fromMouse(false)
	, _mouseButton(0)
	, _clickCount(1) { }

void Touch::setEnabled(bool var) {
	_flags.set(Touch::Enabled, var);
}

bool Touch::isEnabled() const noexcept {
	return _flags.isOn(Touch::Enabled);
}

bool Touch::isFirst() const noexcept {
	return _flags.isOn(Touch::IsFirst);
}

int Touch::getId() const noexcept {
	return _id;
}

Vec2 Touch::getDelta() const noexcept {
	return _worldLocation - _worldPreLocation;
}

const Vec2& Touch::getLocation() const noexcept {
	return _location;
}

const Vec2& Touch::getPreLocation() const noexcept {
	return _preLocation;
}

const Vec2& Touch::getViewLocation() const noexcept {
	return _viewLocation;
}

const Vec2& Touch::getViewPreLocation() const noexcept {
	return _viewPreLocation;
}

const Vec2& Touch::getWorldLocation() const noexcept {
	return _worldLocation;
}

const Vec2& Touch::getWorldPreLocation() const noexcept {
	return _worldPreLocation;
}

uint32_t Touch::getSource() {
	return _source;
}

bool Touch::isFromMouse() const noexcept {
	return _fromMouse;
}

int Touch::getMouseButton() const noexcept {
	return _mouseButton;
}

int Touch::getClickCount() const noexcept {
	return _clickCount;
}

/* TouchHandler */

TouchHandler::TouchHandler()
	: _swallowTouches(true)
	, _swallowMouseWheel(false) { }

TouchHandler::~TouchHandler() { }

void TouchHandler::setSwallowTouches(bool var) {
	_swallowTouches = var;
}

bool TouchHandler::isSwallowTouches() const noexcept {
	return _swallowTouches;
}

void TouchHandler::setSwallowMouseWheel(bool var) {
	_swallowMouseWheel = var;
}

bool TouchHandler::isSwallowMouseWheel() const noexcept {
	return _swallowMouseWheel;
}

/* NodeTouchHandler */

NodeTouchHandler::NodeTouchHandler(Node* target)
	: _target(target) { }

bool NodeTouchHandler::handle(const SDL_Event& event) {
	// Callbacks may remove the node (and rebuild an entire UI). Keep it alive
	// through this event, but do not keep detached nodes alive between events.
	Ref<Node> targetGuard(_target.get());
	if (!isTargetActive()) return false;
	switch (event.type) {
		case SDL_EVENT_MOUSE_BUTTON_UP:
		case SDL_EVENT_FINGER_CANCELED:
		case SDL_EVENT_FINGER_UP:
			return up(event) && isSwallowTouches();
		case SDL_EVENT_MOUSE_BUTTON_DOWN:
		case SDL_EVENT_FINGER_DOWN:
			return down(event) && isSwallowTouches();
		case SDL_EVENT_MOUSE_MOTION:
			mouseMove(event);
			return move(event) && isSwallowTouches();
		case SDL_EVENT_FINGER_MOTION:
			return move(event) && isSwallowTouches();
		case SDL_EVENT_MOUSE_WHEEL:
			return wheel(event) && isSwallowMouseWheel();
	}
	return false;
}

bool NodeTouchHandler::isTargetActive() const {
	return _target && _target->isRunning() && _target->isTouchEnabled()
		&& _target->_flags.isOff(Node::Cleanup);
}

void NodeTouchHandler::clearTouches() {
	_touchMap.clear();
	_availableTouchIds = {};
}

Touch* NodeTouchHandler::alloc(TouchKey key) {
	auto it = _touchMap.find(key);
	if (it != _touchMap.end()) {
		return it->second;
	}
	if (_availableTouchIds.empty()) {
		Touch* touch = Touch::create(s_cast<int>(_touchMap.size()));
		_touchMap[key] = touch;
		if (_touchMap.size() == 1) {
			touch->_flags.setOn(Touch::IsFirst);
		}
		return touch;
	} else {
		int touchId = _availableTouchIds.top();
		Touch* touch = Touch::create(touchId);
		_touchMap[key] = touch;
		if (_touchMap.size() == 1) {
			touch->_flags.setOn(Touch::IsFirst);
		}
		_availableTouchIds.pop();
		return touch;
	}
}

Touch* NodeTouchHandler::get(TouchKey key) {
	auto it = _touchMap.find(key);
	if (it != _touchMap.end()) {
		return it->second;
	}
	return nullptr;
}

void NodeTouchHandler::collect(TouchKey key) {
	auto it = _touchMap.find(key);
	if (it != _touchMap.end()) {
		_availableTouchIds.push(it->second->_id);
		_touchMap.erase(it);
	}
}

static int unProject(float winx, float winy, float winz, const Matrix& invTransform, const float viewport[4], Vec3& objectCoordinate) {
	Vec4 in, out;
	// Transformation of normalized coordinates between -1 and 1
	in.x = (winx - viewport[0]) / viewport[2] * 2.0f - 1.0f;
	in.y = (winy - viewport[1]) / viewport[3] * 2.0f - 1.0f;
	in.z = 2.0f * winz - 1.0f;
	in.w = 1.0f;
	// Objects coordinates
	Matrix::mulVec4(out, invTransform, in);
	if (out.w == 0.0f) {
		return 0;
	}
	out.w = 1.0f / out.w;
	objectCoordinate.x = out.x * out.w;
	objectCoordinate.y = out.y * out.w;
	objectCoordinate.z = out.z * out.w;
	return 1;
}

Vec2 NodeTouchHandler::getPos(const Vec3& winPos) {
	Vec3 pos = winPos;
	Size viewSize = SharedView.getSize();

	Matrix invMVP;
	{
		Matrix MVP;
		Matrix::mulMtx(MVP, SharedDirector.getViewProjection(), _target->getWorld());
		invMVP.ktm() = ktm::inverse(MVP.ktm());
	}
	Plane plane;
	{
		ktm::fvec3 va{0.0f, 0.0f, 0.0f};
		ktm::fvec3 vb{1.0f, 0.0f, 0.0f};
		ktm::fvec3 vc{0.0f, 1.0f, 0.0f};
		plane.normal = Vec3::from(ktm::normalize(ktm::cross(vb - va, vc - va)));
		plane.distance = -ktm::dot(plane.normal.ktm(), va);
	}

	Vec3 posTarget{pos.x, pos.y, 1.0f};
	float viewPort[4]{0, 0, viewSize.width, viewSize.height};

	Vec3 origin, target;
	unProject(pos.x, pos.y, pos.z, invMVP, viewPort, origin);
	unProject(posTarget.x, posTarget.y, posTarget.z, invMVP, viewPort, target);

	ktm::fvec3 dirNorm = ktm::normalize(target.ktm() - origin.ktm());
	ktm::fvec3 planeNormal = plane.normal.ktm();
	float denom = ktm::dot(dirNorm, planeNormal);
	if (std::abs(denom) >= FLT_EPSILON) {
		float nom = ktm::dot(origin.ktm(), planeNormal) + plane.distance;
		float t = -(nom / denom);
		if (t >= 0) {
			ktm::fvec3 result = origin.ktm() + dirNorm * t;
			return Vec2{result.x, result.y};
		}
	}
	return Vec2{-1.0f, -1.0f};
}

Vec2 NodeTouchHandler::getViewPos(const SDL_Event& event) {
	Vec2 pos{-1.0f, -1.0f};
	switch (event.type) {
		case SDL_EVENT_MOUSE_BUTTON_UP:
		case SDL_EVENT_MOUSE_BUTTON_DOWN: {
			Size size = SharedApplication.getWinSize();
			Vec2 ratio = {s_cast<float>(event.button.x) / size.width, 1.0f - s_cast<float>(event.button.y) / size.height};
			Vec2 winPos = ratio * SharedView.getSize();
			pos = winPos;
			break;
		}
		case SDL_EVENT_MOUSE_MOTION: {
			Size size = SharedApplication.getWinSize();
			Vec2 ratio = {s_cast<float>(event.motion.x) / size.width, 1.0f - s_cast<float>(event.motion.y) / size.height};
			Vec2 winPos = ratio * SharedView.getSize();
			pos = winPos;
			break;
		}
		case SDL_EVENT_FINGER_CANCELED:
		case SDL_EVENT_FINGER_UP:
		case SDL_EVENT_FINGER_DOWN:
		case SDL_EVENT_FINGER_MOTION: {
			Size size = SharedView.getSize();
			Vec2 ratio{event.tfinger.x, 1.0f - event.tfinger.y};
			pos = {ratio.x * size.width, ratio.y * size.height};
			break;
		}
	}
	return pos;
}

Vec2 NodeTouchHandler::getPos(const SDL_Event& event) {
	Vec2 pos = getViewPos(event);
	return getPos({pos.x, pos.y, 0.0f});
}

bool NodeTouchHandler::down(const SDL_Event& event) {
	if (!isTargetActive()) return false;
	TouchKey key{};
	switch (event.type) {
		case SDL_EVENT_MOUSE_BUTTON_DOWN:
			if ((Touch::getSource() & Touch::FromMouseAndTouch) == Touch::FromMouseAndTouch && event.button.which == SDL_TOUCH_MOUSEID) return false;
			if ((Touch::getSource() & Touch::FromMouse) == 0) return false;
			break;
		case SDL_EVENT_FINGER_DOWN:
			if (isSyntheticMouseTouch(event)) return false;
			if (event.tfinger.touchID != TouchDispatcher::PreviewDevice && (Touch::getSource() & Touch::FromTouch) == 0) return false;
			key = {event.tfinger.touchID, event.tfinger.fingerID};
			break;
		default:
			return false;
	}
	const auto touch = filterTap(event, key);
	if (isTargetActive() && touch->isEnabled()) {
		_target->emit("TapBegan"_slice, touch.get());
	}
	return touch->isEnabled();
}

Ref<Touch> NodeTouchHandler::filterTap(const SDL_Event& event, TouchKey key) {
	Vec2 viewPos = getViewPos(event);
	Vec2 pos = getPos({viewPos.x, viewPos.y, 0.0f});
	Ref<Touch> touch(alloc(key));
	if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN) {
		touch->_fromMouse = true;
		touch->_clickCount = event.button.clicks;
		switch (event.button.button) {
			case SDL_BUTTON_RIGHT: touch->_mouseButton = 2; break;
			case SDL_BUTTON_MIDDLE: touch->_mouseButton = 3; break;
			default: touch->_mouseButton = event.button.button; break;
		}
	} else {
		touch->_fromMouse = false;
		touch->_mouseButton = 0;
		touch->_clickCount = 1;
	}
	if (_target->getSize() == Size::zero || Rect(Vec2::zero, _target->getSize()).containsPoint(pos)) {
		touch->_preLocation = touch->_location = pos;
		touch->_viewPreLocation = touch->_viewLocation = viewPos;
		touch->_worldPreLocation = touch->_worldLocation = _target->convertToWorldSpace(pos);
		touch->_flags.setOn(Touch::Selected);
		_target->emit("TapFilter"_slice, touch.get());
	} else {
		touch->setEnabled(false);
	}
	return touch;
}

bool NodeTouchHandler::up(const SDL_Event& event) {
	if (!isTargetActive()) return false;
	TouchKey key{};
	switch (event.type) {
		case SDL_EVENT_MOUSE_BUTTON_UP:
			if ((Touch::getSource() & Touch::FromMouseAndTouch) == Touch::FromMouseAndTouch && event.button.which == SDL_TOUCH_MOUSEID) return false;
			if ((Touch::getSource() & Touch::FromMouse) == 0) return false;
			break;
		case SDL_EVENT_FINGER_CANCELED:
		case SDL_EVENT_FINGER_UP:
			if (isSyntheticMouseTouch(event)) return false;
			if (event.tfinger.touchID != TouchDispatcher::PreviewDevice && (Touch::getSource() & Touch::FromTouch) == 0) return false;
			key = {event.tfinger.touchID, event.tfinger.fingerID};
			break;
		default:
			return false;
	}
	return finishTap(event, key);
}

bool NodeTouchHandler::finishTap(const SDL_Event& event, TouchKey key) {
	Touch* touch = get(key);
	Ref<Touch> touchGuard(touch);
	if (touch) {
		if (touch->isEnabled()) {
			Vec2 viewPos = getViewPos(event);
			Vec2 pos = getPos({viewPos.x, viewPos.y, 0.0f});
			touch->_preLocation = touch->_location;
			touch->_location = pos;
			touch->_viewPreLocation = touch->_viewLocation;
			touch->_viewLocation = viewPos;
			touch->_worldPreLocation = touch->_worldLocation;
			touch->_worldLocation = _target->convertToWorldSpace(pos);
			if (touch->_flags.isOn(Touch::Selected)) {
				_target->emit("TapEnded"_slice, touch);
				if (event.type != SDL_EVENT_FINGER_CANCELED && isTargetActive() && touch->isEnabled()) {
					_target->emit("Tapped"_slice, touch);
				}
			}
			collect(key);
			return true;
		}
		collect(key);
	}
	return false;
}

bool NodeTouchHandler::move(const SDL_Event& event) {
	if (!isTargetActive()) return false;
	Touch* touch = nullptr;
	switch (event.type) {
		case SDL_EVENT_MOUSE_MOTION:
			if ((Touch::getSource() & Touch::FromMouseAndTouch) == Touch::FromMouseAndTouch && event.motion.which == SDL_TOUCH_MOUSEID) return false;
			if ((Touch::getSource() & Touch::FromMouse) == 0) return false;
			touch = get({0, 0});
			break;
		case SDL_EVENT_FINGER_MOTION:
			if (isSyntheticMouseTouch(event)) return false;
			if ((Touch::getSource() & Touch::FromTouch) == 0) return false;
			touch = get({event.tfinger.touchID, event.tfinger.fingerID});
			break;
		default:
			return false;
	}
	return moveTap(event, touch);
}

bool NodeTouchHandler::moveTap(const SDL_Event& event, Touch* touch) {
	if (touch && touch->isEnabled()) {
		Ref<Touch> touchGuard(touch);
		Vec2 viewPos = getViewPos(event);
		Vec2 pos = getPos({viewPos.x, viewPos.y, 0.0f});
		touch->_preLocation = touch->_location;
		touch->_location = pos;
		touch->_viewPreLocation = touch->_viewLocation;
		touch->_viewLocation = viewPos;
		touch->_worldPreLocation = touch->_worldLocation;
		touch->_worldLocation = _target->convertToWorldSpace(pos);
		_target->emit("TapMoved"_slice, touch);
		if (!isTargetActive() || !touch->isEnabled()) return true;
		if (_target->getSize() != Size::zero) {
			bool inBound = Rect(Vec2::zero, _target->getSize()).containsPoint(pos);
			if (touch->_flags.isOn(Touch::Selected) != inBound) {
				touch->_flags.toggle(Touch::Selected);
				if (touch->_flags.isOn(Touch::Selected)) {
					if (touch->isEnabled()) {
						_target->emit("TapBegan"_slice, touch);
					}
				} else {
					_target->emit("TapEnded"_slice, touch);
				}
			}
		}
		return true;
	}
	return false;
}

void NodeTouchHandler::mouseMove(const SDL_Event& event) {
	if (!isTargetActive() || event.motion.which == SDL_TOUCH_MOUSEID) return;
	if (!_target->_signal) return;
	auto slot = _target->_signal->getSlot("MouseMove"_slice);
	if (!slot || !slot->getHandler()) return;

	Vec2 viewPos = getViewPos(event);
	Vec2 pos = getPos({viewPos.x, viewPos.y, 0.0f});
	if (!_mouseMoveTouch) {
		_mouseMoveTouch = Touch::create(0);
		_mouseMoveTouch->_fromMouse = true;
		_mouseMoveTouch->_flags.setOn(Touch::IsFirst);
		_mouseMoveTouch->_preLocation = _mouseMoveTouch->_location = pos;
		_mouseMoveTouch->_viewPreLocation = _mouseMoveTouch->_viewLocation = viewPos;
		_mouseMoveTouch->_worldPreLocation = _mouseMoveTouch->_worldLocation = _target->convertToWorldSpace(pos);
	} else {
		_mouseMoveTouch->_preLocation = _mouseMoveTouch->_location;
		_mouseMoveTouch->_location = pos;
		_mouseMoveTouch->_viewPreLocation = _mouseMoveTouch->_viewLocation;
		_mouseMoveTouch->_viewLocation = viewPos;
		_mouseMoveTouch->_worldPreLocation = _mouseMoveTouch->_worldLocation;
		_mouseMoveTouch->_worldLocation = _target->convertToWorldSpace(pos);
	}
	_target->emit("MouseMove"_slice, _mouseMoveTouch.get());
}

bool NodeTouchHandler::wheel(const SDL_Event& event) {
	if (!isTargetActive()) return false;
	Size size = SharedApplication.getWinSize();
	Vec2 ratio = {event.wheel.mouse_x / size.width, 1.0f - event.wheel.mouse_y / size.height};
	Vec2 winPos = ratio * SharedView.getSize();
	Vec2 pos = getPos({winPos.x, winPos.y, 0.0f});
	if (_target->getSize() != Size::zero && Rect(Vec2::zero, _target->getSize()).containsPoint(pos)) {
		_target->emit("MouseWheel"_slice, Vec2{s_cast<float>(event.wheel.x), s_cast<float>(event.wheel.y)});
		return true;
	}
	return false;
}

bool NodeTouchHandler::gesture(const Gesture& event) {
	Ref<Node> targetGuard(_target.get());
	if (!isTargetActive()) return false;
	Vec2 viewPos = event.center * SharedView.getSize();
	Vec2 pos = getPos({viewPos.x, viewPos.y, 0.0f});
	if (_target->getSize() != Size::zero && !Rect(Vec2::zero, _target->getSize()).containsPoint(pos)) return false;
	_target->emit("Gesture"_slice, pos, event.numFingers, event.deltaDist, event.deltaAngle);
	return isSwallowTouches();
}

/* UITouchHandler */

UITouchHandler::UITouchHandler()
	: _mousePos{-1.0f, -1.0f}
	, _mouseWheel{Vec2::zero}
	, _mouseDelta{Vec2::zero}
	, _touchSwallowed(false)
	, _wheelSwallowed(false)
	, _leftButtonPressed(false)
	, _middleButtonPressed(false)
	, _rightButtonPressed(false) {
	setSwallowMouseWheel(true);
	SharedApplication.eventHandler += std::make_pair(this, &UITouchHandler::handleEvent);
}

UITouchHandler::~UITouchHandler() {
	SharedApplication.eventHandler -= std::make_pair(this, &UITouchHandler::handleEvent);
}

bool UITouchHandler::isTouchSwallowed() const noexcept {
	return _touchSwallowed;
}

void UITouchHandler::setTouchSwallowed(bool value) {
	_touchSwallowed = value;
}

bool UITouchHandler::isWheelSwallowed() const noexcept {
	return _wheelSwallowed;
}

void UITouchHandler::setWheelSwallowed(bool value) {
	_wheelSwallowed = value;
}

const Vec2& UITouchHandler::getMousePos() const noexcept {
	return _mousePos;
}

const Vec2& UITouchHandler::getMouseDelta() const noexcept {
	return _mouseDelta;
}

Vec2 UITouchHandler::getMouseWheel() const noexcept {
	return _mouseWheel;
}

bool UITouchHandler::isLeftButtonPressed() const noexcept {
	return _leftButtonPressed;
}

bool UITouchHandler::isRightButtonPressed() const noexcept {
	return _rightButtonPressed;
}

bool UITouchHandler::isMiddleButtonPressed() const noexcept {
	return _middleButtonPressed;
}

void UITouchHandler::clear() {
	_mouseWheel = Vec2::zero;
	_mouseDelta = Vec2::zero;
	_touchSwallowed = false;
	_wheelSwallowed = false;
}

bool UITouchHandler::handle(const SDL_Event& event) {
	switch (event.type) {
		case SDL_EVENT_MOUSE_BUTTON_DOWN:
		case SDL_EVENT_FINGER_DOWN:
			return _touchSwallowed;
		case SDL_EVENT_MOUSE_WHEEL:
			return _wheelSwallowed;
	}
	return false;
}

void UITouchHandler::handleEvent(const SDL_Event& event) {
	switch (event.type) {
		case SDL_EVENT_MOUSE_WHEEL: {
			_mouseWheel = Vec2{s_cast<float>(event.wheel.x), s_cast<float>(event.wheel.y)};
			break;
		}
		case SDL_EVENT_MOUSE_BUTTON_DOWN: {
			if (event.button.button == SDL_BUTTON_LEFT) _leftButtonPressed = true;
			if (event.button.button == SDL_BUTTON_RIGHT) _rightButtonPressed = true;
			if (event.button.button == SDL_BUTTON_MIDDLE) _middleButtonPressed = true;
			break;
		}
		case SDL_EVENT_MOUSE_BUTTON_UP: {
			if (event.button.button == SDL_BUTTON_LEFT) _leftButtonPressed = false;
			if (event.button.button == SDL_BUTTON_RIGHT) _rightButtonPressed = false;
			if (event.button.button == SDL_BUTTON_MIDDLE) _middleButtonPressed = false;
			break;
		}
		case SDL_EVENT_MOUSE_MOTION: {
			Size visualSize = SharedApplication.getVisualSize();
			Size winSize = SharedApplication.getWinSize();
			_mouseDelta += Vec2{
				s_cast<float>(event.motion.xrel) * visualSize.width / winSize.width,
				s_cast<float>(event.motion.yrel) * visualSize.height / winSize.height};
			_mousePos = {
				s_cast<float>(event.motion.x) * visualSize.width / winSize.width,
				s_cast<float>(event.motion.y) * visualSize.height / winSize.height};
			break;
		}
	}
}

/* TouchDispatcher */

void TouchDispatcher::add(const SDL_Event& event) {
	// SDL3 automatically captures mouse drags on its video thread. Windows
	// rejects explicit SDL_CaptureMouse calls from this logic thread.
	_events.push_back(event);

	// SDL3 no longer synthesizes SDL_MULTIGESTURE. Keep gestures separate from
	// the motion that caused them so each event can be swallowed independently.
	// These endpoints also exist in Emscripten's SDL 3.4 port.
	if (event.type < SDL_EVENT_FINGER_DOWN || event.type > SDL_EVENT_FINGER_CANCELED) return;
	const auto& finger = event.tfinger;
	// Cocoa also labels trackpad fingers as SDL_MOUSE_TOUCHID, but sends
	// them without a window. Only skip window-bound mouse emulation.
	if (finger.touchID == SDL_MOUSE_TOUCHID && finger.windowID != 0) return;
	Vec2 point{finger.x, finger.y};
	if (event.type == SDL_EVENT_FINGER_DOWN) {
		_fingers[finger.touchID][finger.fingerID] = point;
		return;
	}
	auto device = _fingers.find(finger.touchID);
	if (device == _fingers.end()) return;
	auto& fingers = device->second;
	if (event.type == SDL_EVENT_FINGER_UP || event.type == SDL_EVENT_FINGER_CANCELED) {
		fingers.erase(finger.fingerID);
		if (fingers.empty()) _fingers.erase(device);
		return;
	}
	auto moving = fingers.find(finger.fingerID);
	if (moving == fingers.end()) return;
	const Vec2 previous = moving->second;
	moving->second = point;
	if (fingers.size() < 2) return;

	// Use SDL2's normalized, top-down coordinates for the radial and angular
	// deltas. Only the centroid sent to the node uses Dora's bottom-up Y axis.
	Vec2 center = Vec2::zero;
	for (const auto& entry : fingers) center += entry.second;
	const auto count = s_cast<float>(fingers.size());
	center /= count;
	const Vec2 oldCenter = center - (point - previous) / count;
	const Vec2 before = previous - oldCenter;
	const Vec2 after = point - center;
	const float oldRadius = before.length();
	const float radius = after.length();
	const float angle = oldRadius > 0 && radius > 0
		? std::atan2(before.x * after.y - before.y * after.x, before.dot(after)) : 0.0f;
	_events.emplace_back(TouchHandler::Gesture{
		{center.x, 1.0f - center.y}, s_cast<uint16_t>(fingers.size()),
		oldRadius > 0 ? radius - oldRadius : 0.0f, ktm::degrees(angle)});
}

void TouchDispatcher::add(const std::weak_ptr<TouchHandler>& handler) {
	_handlers.push_back(handler);
}

bool TouchDispatcher::hasEvents() {
	return !_events.empty();
}

void TouchDispatcher::dispatch(const std::function<bool()>& active) {
	if (!_events.empty() && !_handlers.empty()) {
		for (auto it = _handlers.rbegin(); it != _handlers.rend(); ++it) {
			if (active && !active()) break;
			auto handler = it->lock();
			if (!handler) continue;
			for (auto eit = _events.begin(); eit != _events.end();) {
				auto e = std::any_cast<SDL_Event>(&*eit);
				const bool swallowed = e ? handler->handle(*e)
				                         : handler->gesture(std::any_cast<const TouchHandler::Gesture&>(*eit));
				if (swallowed) {
					eit = _events.erase(eit);
				} else {
					++eit;
				}
			}
			if (_events.empty()) {
				break;
			}
		}
	}
	clearHandlers();
}

void TouchDispatcher::clearHandlers() {
	_handlers.clear();
}

void TouchDispatcher::clearEvents() {
	_events.clear();
}

NS_DORA_END
