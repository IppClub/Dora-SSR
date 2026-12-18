#pragma once

#include "Basic/Application.h"
#include "Input/Controller.h"
#include "Node/DrawNode.h"
#include "SDL.h"

NS_DORA_BEGIN

class VirtualPointer {
public:
	void update(Node* layer, double deltaTime) {
		const auto size = SharedApplication.getWinSize();
		const auto buffer = SharedApplication.getBufferSize();
		if (size.width <= 0 || size.height <= 0 || buffer.width <= 0 || buffer.height <= 0) return;
		const auto ids = SharedController.getControllerIds();
		const bool connected = !ids.empty();
		if (!connected && !_connected) return;
		const bool initialized = !_pointerNode || !_pointerNode->getParent();
		if (initialized) {
			_pointerPos = Vec2{size.width * 0.5f, size.height * 0.5f};
			_pointerNode = Node::create();
			auto draw = DrawNode::create();
			_pointerNode->addChild(draw);
			_pointerNode->addTo(layer, 100000);
			_pointerDraw = draw;
		}
		const bool justConnected = connected && !_connected;
		if (_connected != connected) {
			_connected = connected;
			_pointerNode->setVisible(connected);
			SharedApplication.invokeInRender([connected] {
				if (connected) SDL_HideCursor();
				else if (!SDL_GetWindowRelativeMouseMode(SharedApplication.getSDLWindow())) SDL_ShowCursor();
			});
		} else if (initialized) {
			_pointerNode->setVisible(connected);
		}
		const int controllerId = connected ? static_cast<int>(ids.front()) : -1;

		float ax = SharedController.getAxis(controllerId, _horizontal);
		float ay = SharedController.getAxis(controllerId, _vertical);
		if (std::abs(ax) < 0.12f) ax = 0.0f;
		if (std::abs(ay) < 0.12f) ay = 0.0f;

		const auto previous = _pointerPos;
		const float step = 520.0f * s_cast<float>(deltaTime);
		_pointerPos.x = std::clamp(_pointerPos.x + ax * step, 0.0f, size.width - 1.0f);
		_pointerPos.y = std::clamp(_pointerPos.y + ay * step, 0.0f, size.height - 1.0f);
		const auto delta = _pointerPos - previous;
		// Use held state to preserve drags across frames.
		const bool left = SharedController.isButtonPressed(controllerId, _primary);
		const bool right = SharedController.isButtonPressed(controllerId, _secondary);

		if (connected && (initialized || justConnected || delta != Vec2::zero)) {
			SDL_Event event{};
			event.type = SDL_EVENT_MOUSE_MOTION;
			event.motion.which = 0;
			event.motion.x = _pointerPos.x;
			event.motion.y = _pointerPos.y;
			event.motion.xrel = delta.x;
			event.motion.yrel = delta.y;
			event.motion.state = (_pointerLeft ? SDL_BUTTON_LMASK : 0) | (_pointerRight ? SDL_BUTTON_RMASK : 0);
			SDL_PushEvent(&event);
		}

		auto pushButton = [&](bool down, Uint8 button) {
			SDL_Event event{};
			event.type = down ? SDL_EVENT_MOUSE_BUTTON_DOWN : SDL_EVENT_MOUSE_BUTTON_UP;
			event.button.which = 0;
			event.button.button = button;
			event.button.down = down;
			event.button.clicks = 1;
			event.button.x = _pointerPos.x;
			event.button.y = _pointerPos.y;
			SDL_PushEvent(&event);
		};
		if (left != _pointerLeft) {
			pushButton(left, SDL_BUTTON_LEFT);
			_pointerLeft = left;
		}
		if (right != _pointerRight) {
			pushButton(right, SDL_BUTTON_RIGHT);
			_pointerRight = right;
		}

		if (!connected) return;
		auto* draw = _pointerDraw.get();
		draw->clear();
		const float cx = (_pointerPos.x / size.width - 0.5f) * buffer.width;
		const float cy = (0.5f - _pointerPos.y / size.height) * buffer.height;
		const Vec2 verts[] = {
			{cx, cy},
			{cx, cy - 15.0f},
			{cx + 4.0f, cy - 11.0f},
			{cx + 7.0f, cy - 16.0f},
			{cx + 9.0f, cy - 15.0f},
			{cx + 6.0f, cy - 10.0f},
			{cx + 11.0f, cy - 10.0f},
		};
		draw->drawPolygon(verts, 7, Color(0xFFFFFFFFu), 1.0f, Color(0xFF101014u));
	}

private:
	static const char* binding(const char* key, const char* fallback) {
		const auto* value = SDL_GetHint(key);
		return value && *value ? value : fallback;
	}
	const std::string _horizontal = binding("DORA_POINTER_X", "leftx");
	const std::string _vertical = binding("DORA_POINTER_Y", "lefty");
	const std::string _primary = binding("DORA_POINTER_PRIMARY", "leftstick");
	const std::string _secondary = binding("DORA_POINTER_SECONDARY", "rightstick");
	Ref<Node> _pointerNode;
	Ref<DrawNode> _pointerDraw;
	Vec2 _pointerPos;
	bool _connected = false;
	bool _pointerLeft = false;
	bool _pointerRight = false;
};

NS_DORA_END
