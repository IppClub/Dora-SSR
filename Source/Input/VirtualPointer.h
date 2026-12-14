#pragma once

#include "Basic/Application.h"
#include "Input/Controller.h"
#include "Node/DrawNode.h"
#include "SDL.h"

NS_DORA_BEGIN

class VirtualPointer {
public:
	void update(Node* layer, double deltaTime) {
		const auto size = SharedApplication.getBufferSize();
		if (size.width <= 0 || size.height <= 0) return;
		if (!_pointerReady || !_pointerNode->getParent()) {
			_pointerPos = Vec2{size.width * 0.5f, size.height * 0.5f};
			_pointerNode = Node::create();
			auto draw = DrawNode::create();
			_pointerNode->addChild(draw);
			_pointerNode->addTo(layer, 100000);
			_pointerDraw = draw;
			_pointerReady = true;
			SDL_HideCursor();
		}

		const auto ids = SharedController.getControllerIds();
		const int controllerId = ids.empty() ? 0 : ids.front();

		float ax = SharedController.getAxis(controllerId, _horizontal);
		float ay = SharedController.getAxis(controllerId, _vertical);
		if (std::abs(ax) < 0.12f) ax = 0.0f;
		if (std::abs(ay) < 0.12f) ay = 0.0f;

		bool moved = false;
		if (ax != 0.0f || ay != 0.0f) {
			const float step = 520.0f * s_cast<float>(deltaTime);
			_pointerPos.x = std::max(0.0f, std::min(size.width - 1.0f, _pointerPos.x + ax * step));
			_pointerPos.y = std::max(0.0f, std::min(size.height - 1.0f, _pointerPos.y + ay * step));
			moved = true;
		}

		// Use held state to preserve drags across frames.
		const bool left = SharedController.isButtonPressed(controllerId, _primary);
		const bool right = SharedController.isButtonPressed(controllerId, _secondary);

		if (moved) {
			SDL_Event event{};
			event.type = SDL_EVENT_MOUSE_MOTION;
			event.motion.which = 0;
			event.motion.x = s_cast<Sint32>(_pointerPos.x);
			event.motion.y = s_cast<Sint32>(_pointerPos.y);
			event.motion.state = (left ? SDL_BUTTON_LMASK : 0) | (right ? SDL_BUTTON_RMASK : 0);
			SDL_PushEvent(&event);
		}

		auto pushButton = [&](bool down, Uint8 button) {
			SDL_Event event{};
			event.type = down ? SDL_EVENT_MOUSE_BUTTON_DOWN : SDL_EVENT_MOUSE_BUTTON_UP;
			event.button.which = 0;
			event.button.button = button;
			event.button.down = down;
			event.button.clicks = 1;
			event.button.x = s_cast<Sint32>(_pointerPos.x);
			event.button.y = s_cast<Sint32>(_pointerPos.y);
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

		auto* draw = _pointerDraw.get();
		draw->clear();
		const float cx = _pointerPos.x - size.width * 0.5f;
		const float cy = size.height * 0.5f - _pointerPos.y;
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
		SDL_HideCursor();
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
	bool _pointerReady = false;
	bool _pointerLeft = false;
	bool _pointerRight = false;
};

NS_DORA_END
