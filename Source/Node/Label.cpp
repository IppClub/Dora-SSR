/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"

#include "Node/Label.h"

#include "Basic/Content.h"
#include "Basic/Director.h"
#include "Cache/FontCache.h"
#include "Effect/Effect.h"
#include "Node/Sprite.h"
#include "Other/utf8.h"
#include "Render/View.h"

NS_DORA_BEGIN

/* Label*/

const float Label::AutomaticWidth = -1.0f;

static float GetFontScale(uint32_t fontSize, bool sdf) {
	return sdf ? s_cast<float>(fontSize) / s_cast<float>(DORA_SDF_FONT_BASE_SIZE) : 1.0f;
}

static float GetFontScale(String fontStr) {
	auto tokens = fontStr.split(";"_slice);
	if (tokens.size() == 3 && tokens.back() == "true"_slice) {
		auto it = tokens.begin();
		uint32_t fontSize = s_cast<uint32_t>((++it)->toInt());
		return GetFontScale(fontSize, true);
	}
	return 1.0f;
}

static Vec2 GetSDFSmoothing(float fontScale) {
	// A small contour outset restores weight without discarding subpixel coverage.
	constexpr float edge = 0.684f;
	// Keep small text antialiased; larger text needs a narrower pixel transition.
	float baseSoftness = 0.012f - 0.003f * Math::clamp((fontScale - 0.5f) * 2.0f, 0.0f, 1.0f);
	float softness = Math::clamp(baseSoftness / std::max(fontScale, 0.01f), 0.001f, 0.08f);
	return {edge - softness, edge + softness};
}

namespace {

constexpr float MaxSDFOutlineWidth = 0.25f;
constexpr float MinSDFSmoothingGap = 0.001f;

float ClampSDFOutlineWidth(float width) {
	if (!std::isfinite(width)) return 0.0f;
	return Math::clamp(width, 0.0f, MaxSDFOutlineWidth);
}

Vec2 ClampSDFSmoothing(Vec2 smoothing, const Vec2& fallback) {
	float lower = std::isfinite(smoothing.x) ? Math::clamp(smoothing.x, 0.0f, 1.0f) : fallback.x;
	float upper = std::isfinite(smoothing.y) ? Math::clamp(smoothing.y, 0.0f, 1.0f) : fallback.y;
	if (lower > upper) std::swap(lower, upper);
	if (upper - lower < MinSDFSmoothingGap) {
		lower = Math::clamp((lower + upper - MinSDFSmoothingGap) * 0.5f, 0.0f, 1.0f - MinSDFSmoothingGap);
		upper = lower + MinSDFSmoothingGap;
	}
	return {lower, upper};
}

} // namespace

Label::Label(String fontName, uint32_t fontSize, bool sdf)
	: _alphaRef(0)
	, _spacing(0)
	, _textWidth(Label::AutomaticWidth)
	, _lineGap(0.0f)
	, _fontScale(GetFontScale(fontSize, sdf))
	, _alignment(TextAlign::Center)
	, _outlineColor(0x0)
	, _outlineWidth(0.0f)
	, _smooth(sdf ? GetSDFSmoothing(_fontScale) : Vec2::zero)
	, _font(SharedFontCache.load(fontName, fontSize, sdf))
	, _blendFunc(BlendFunc::Default)
	, _effect(sdf ? SharedFontCache.getSDFEffect() : SharedFontCache.getDefaultEffect()) {
	if (_font) {
		_lineGap = _font->getInfo().lineGap * _fontScale;
		_flags.setOff(Node::TraverseEnabled);
		_flags.setOn(Label::TextBatched);
		if (sdf) _flags.setOn(Label::SDFSmoothingAuto);
	}
}

Label::Label(String fontStr)
	: _alphaRef(0)
	, _spacing(0)
	, _textWidth(Label::AutomaticWidth)
	, _lineGap(0.0f)
	, _fontScale(GetFontScale(fontStr))
	, _alignment(TextAlign::Center)
	, _outlineColor(0x0)
	, _outlineWidth(0.0f)
	, _smooth(GetSDFSmoothing(_fontScale))
	, _font(SharedFontCache.load(fontStr))
	, _blendFunc(BlendFunc::Default) {
	if (_font) {
		_effect = _font->getInfo().sdf ? SharedFontCache.getSDFEffect() : SharedFontCache.getDefaultEffect();
		_lineGap = _font->getInfo().lineGap * _fontScale;
		_flags.setOff(Node::TraverseEnabled);
		_flags.setOn(Label::TextBatched);
		if (_font->getInfo().sdf) _flags.setOn(Label::SDFSmoothingAuto);
	}
}

Label::~Label() { }

bool Label::init() {
	if (!Node::init()) return false;
	if (!_font) {
		setAsManaged();
		return false;
	}
	return true;
}

void Label::setTextWidth(float var) {
	if (var < 0.0f) {
		var = Label::AutomaticWidth;
	}
	if (_textWidth != var) {
		_textWidth = var;
		updateLabel();
	}
}

float Label::getTextWidth() const noexcept {
	return _textWidth;
}

void Label::setSpacing(float var) {
	if (_spacing != var) {
		_spacing = var;
		updateLabel();
	}
}

float Label::getSpacing() const noexcept {
	return _spacing;
}

void Label::setLineGap(float var) {
	if (_lineGap != var) {
		_lineGap = var;
		updateLabel();
	}
}

float Label::getLineGap() const noexcept {
	return _lineGap;
}

void Label::setAlignment(TextAlign var) {
	if (_alignment != var) {
		_alignment = var;
		updateLabel();
	}
}

TextAlign Label::getAlignment() const noexcept {
	return _alignment;
}

void Label::setText(String var) {
	_textUTF8 = var.toString();
	updateLabel();
}

const std::string& Label::getText() const noexcept {
	return _textUTF8;
}

void Label::setBlendFunc(const BlendFunc& var) {
	_blendFunc = var;
	for (const auto& fontChar : _characters) {
		if (fontChar && fontChar->sprite) {
			fontChar->sprite->setBlendFunc(var);
		}
	}
}

const BlendFunc& Label::getBlendFunc() const noexcept {
	return _blendFunc;
}

void Label::setEffect(SpriteEffect* var) {
	_effect = var;
	for (const auto& fontChar : _characters) {
		if (fontChar && fontChar->sprite) {
			fontChar->sprite->setEffect(var);
		}
	}
}

SpriteEffect* Label::getEffect() const noexcept {
	return _effect;
}

void Label::setDepthWrite(bool var) {
	_flags.set(Label::DepthWrite, var);
}

bool Label::isDepthWrite() const noexcept {
	return _flags.isOn(Label::DepthWrite);
}

void Label::setAlphaRef(float var) {
	_alphaRef = s_cast<uint8_t>(255.0f * Math::clamp(var, 0.0f, 1.0f));
}

float Label::getAlphaRef() const noexcept {
	return _alphaRef / 255.0f;
}

void Label::setRenderOrder(int var) {
	Node::setRenderOrder(var);
	for (const auto& fontChar : _characters) {
		if (fontChar && fontChar->sprite) {
			fontChar->sprite->setRenderOrder(var);
		}
	}
}

void Label::setBatched(bool var) {
	if (_flags.isOn(Label::TextBatched) == var) {
		return;
	}
	_flags.set(Label::TextBatched, var);
	if (var) {
		for (const auto& fontChar : _characters) {
			if (fontChar && fontChar->sprite) {
				fontChar->sprite->removeFromParent();
				fontChar->sprite = nullptr;
			}
		}
		_flags.setOn(Label::QuadDirty);
	} else {
		setText(_textUTF8.c_str());
	}
}

bool Label::isBatched() const noexcept {
	return _flags.isOn(Label::TextBatched);
}

void Label::setOutlineColor(Color var) {
	_outlineColor = var;
}

Color Label::getOutlineColor() const noexcept {
	return _outlineColor;
}

void Label::setOutlineWidth(float var) {
	_outlineWidth = ClampSDFOutlineWidth(var);
}

float Label::getOutlineWidth() const noexcept {
	return _outlineWidth;
}

void Label::setSmooth(Vec2 var) {
	_smooth = ClampSDFSmoothing(var, GetSDFSmoothing(_fontScale));
	_flags.setOff(Label::SDFSmoothingAuto);
}

Vec2 Label::getSmooth() const noexcept {
	return _smooth;
}

Sprite* Label::getCharacter(int index) const {
	if (0 <= index && index < s_cast<int>(_text.size())) {
		return _characters[index] ? _characters[index]->sprite : nullptr;
	}
	return nullptr;
}

int Label::getCharacterCount() const {
	return s_cast<int>(_text.size());
}

float Label::getLetterPosXLeft(CharItem* item) {
	return item->startX;
}

float Label::getLetterPosXRight(CharItem* item) {
	return item->pos.x + item->rect.getWidth() * _fontScale * 0.5f;
}

void Label::updateCharacters(const std::vector<uint32_t>& chars) {
	if (!_font) return;
	float nextFontPositionX = 0;
	float nextFontPositionY = 0;
	uint32_t prev = 0;
	float kerningAmount = 0;
	Size finalSize;
	float longestLine = 0;
	float totalHeight = 0;
	uint32_t quantityOfLines = 1;

	for (size_t i = 0; i < _characters.size(); i++) {
		if (_characters[i] && _characters[i]->sprite) {
			_characters[i]->sprite->setVisible(false);
		}
	}

	if (_characters.size() < chars.size()) {
		_characters.resize(chars.size());
	}

	for (uint32_t ch : chars) {
		if (ch == '\n') {
			quantityOfLines++;
		}
	}

	const bgfx::FontInfo& fontInfo = _font->getInfo();
	float lineHeight = (fontInfo.ascender - fontInfo.descender) * _fontScale + _lineGap;
	totalHeight = lineHeight * quantityOfLines - (quantityOfLines > 0 ? _lineGap : 0);
	nextFontPositionY = lineHeight * quantityOfLines - lineHeight;

	float padding = fontInfo.sdf ? fontInfo.pixelSize * SDF_FONT_BUFFER_PADDING_RATIO * _fontScale : 0;

	const bgfx::GlyphInfo* fontDef = nullptr;
	for (size_t i = 0; i < chars.size(); i++) {
		uint32_t ch = chars[i];
		CharItem* fontChar = _characters[i].get();

		bool isTab = ch == '\t';
		if (isTab) {
			ch = ' ';
		}

		if (ch == '\n') {
			nextFontPositionX = 0;
			nextFontPositionY -= lineHeight;
			if (fontChar) {
				fontChar->code = ch;
				if (fontChar->sprite) {
					fontChar->sprite->setVisible(false);
				}
			}
			continue;
		}

		kerningAmount = s_cast<float>(SharedFontManager.getKerning(_font->getHandle(), prev, ch)) * _fontScale + _spacing;

		fontDef = SharedFontCache.getGlyphInfo(_font, ch);
		if (!fontDef) {
			ch = '?';
			fontDef = SharedFontCache.getGlyphInfo(_font, '?');
			if (!fontDef) {
				Warn("attempted to use character not defined in this font: {}", ch);
				continue;
			}
		}

		bool createSprite = false;
		if (fontChar) {
			if (fontChar->sprite) {
				SharedFontCache.updateCharacter(fontChar->sprite, _font, ch);
				fontChar->sprite->setScaleX(_fontScale);
				fontChar->sprite->setScaleY(_fontScale);
				fontChar->sprite->setVisible(ch != '\0');
			} else if (_flags.isOff(Label::TextBatched)) {
				createSprite = true;
			}
		} else {
			_characters[i] = New<CharItem>();
			fontChar = _characters[i].get();
			if (_flags.isOff(Label::TextBatched)) {
				createSprite = true;
			}
		}
		fontChar->code = ch;
		if (createSprite) {
			Sprite* sprite = SharedFontCache.createCharacter(_font, ch);
			sprite->setScaleX(_fontScale);
			sprite->setScaleY(_fontScale);
			sprite->setBlendFunc(_blendFunc);
			sprite->setRenderOrder(getRenderOrder());
			sprite->setDepthWrite(isDepthWrite());
			sprite->setEffect(_effect);
			sprite->setVisible(ch != '\0');
			addChild(sprite);
			fontChar->sprite = sprite;
		}
		std::tie(fontChar->texture, fontChar->rect) = SharedFontCache.getCharacterInfo(_font, ch);

		float yOffset = -fontDef->offset_y;
		Vec2 fontPos = Vec2{
			nextFontPositionX + fontDef->offset_x * _fontScale + fontDef->width * _fontScale * 0.5f + kerningAmount - padding,
			nextFontPositionY + yOffset * _fontScale - fontDef->height * _fontScale * 0.5f - fontInfo.descender * _fontScale + padding};
		fontChar->pos = fontPos;
		fontChar->startX = nextFontPositionX;
		if (fontChar->sprite) {
			fontChar->sprite->setPosition(fontPos);
		}

		// update kerning
		nextFontPositionX += fontDef->advance_x * _fontScale * (isTab ? 2 : 1) + kerningAmount;
		prev = ch;
		if (longestLine < nextFontPositionX) {
			longestLine = nextFontPositionX;
		}
	}

	if (_textWidth > 0) {
		finalSize.width = _textWidth;
	} else if (fontDef) {
		// If the last character processed has an xAdvance which is less that the width of the characters image, then we need
		// to adjust the width of the string to take this into account, or the character will overlap the end of the bounding
		// box
		if (fontDef->advance_x < fontDef->width) {
			finalSize.width = longestLine + (fontDef->width - fontDef->advance_x) * _fontScale;
		} else {
			finalSize.width = longestLine;
		}
	} else {
		finalSize.width = 0.0f;
	}
	finalSize.height = totalHeight;
	setSize(finalSize);
}

void Label::updateLabel() {
	if (!_font) return;
	_text = CodeCvt::utf8_get_characters(_textUTF8.c_str());
	_text.push_back('\0');

	if (_flags.isOn(Label::TextBatched)) {
		_flags.setOn(Label::QuadDirty);
	}

	// Step 0: Create characters
	updateCharacters(_text);

	if (_text.empty()) return;

	// Step 1: Make multiline
	if (_textWidth >= 0) {
		// Step 1: Make multiline
		int stringLength = s_cast<int>(_text.size());
		std::vector<uint32_t> multiline_string;
		multiline_string.reserve(stringLength);
		std::vector<uint32_t> last_word;
		last_word.reserve(stringLength);

		int i = 0;
		bool start_line = false, start_word = false, skiped_one = false;
		float startOfLine = -1, startOfWord = -1;

		for (int j = 0; j < stringLength; j++) {
			int justSkipped = 0;
			CharItem* characterItem;
			while (!(characterItem = _characters[j + justSkipped].get()) || characterItem->code == '\n') {
				justSkipped++;
				if (j + justSkipped >= stringLength) {
					break;
				}
			}
			j += justSkipped;

			if (i >= stringLength || !characterItem) break;

			uint32_t character = _text[i];

			if (!start_word) {
				startOfWord = getLetterPosXLeft(characterItem);
				start_word = true;
			}
			if (!start_line) {
				startOfLine = startOfWord;
				start_line = true;
			}

			// Newline.
			if (character == '\n') {
				CodeCvt::utf8_trim_ws(last_word);
				for (int n = 0; n < justSkipped; n++) {
					last_word.push_back('\n');
				}
				multiline_string.insert(
					multiline_string.end(),
					last_word.begin(),
					last_word.end());
				last_word.clear();
				start_word = false;
				start_line = false;
				startOfWord = -1;
				startOfLine = -1;
				i += justSkipped;

				if (i >= stringLength) break;

				character = _text[i];
				if (!start_word) {
					startOfWord = getLetterPosXLeft(characterItem);
					start_word = true;
				}
				if (!start_line) {
					startOfLine = startOfWord;
					start_line = true;
				}
			}

			// Whitespace.
			if (CodeCvt::utf8_isspace(character)) {
				last_word.push_back(character);
				multiline_string.insert(
					multiline_string.end(),
					last_word.begin(),
					last_word.end());
				last_word.clear();
				start_word = false;
				startOfWord = -1;
				i++;
				continue;
			}

			// Out of bounds.
			if (i > 0 && !skiped_one && getLetterPosXRight(characterItem) - startOfLine > _textWidth) {
				if (character <= 255 && std::isalnum(character)) {
					last_word.push_back(character);
					int found = CodeCvt::utf8_find_last_not_alnum(last_word);
					if (found != -1) {
						auto begin = last_word.begin();
						auto end = last_word.begin() + found + 1;
						multiline_string.insert(multiline_string.end(), begin, end);
						multiline_string.push_back('\n');
						last_word.erase(begin, end);
						startOfWord = getLetterPosXLeft(_characters[i - last_word.size()].get());
						start_word = true;
						startOfLine = startOfWord;
						start_line = true;
						i++;
					} else {
						found = -1;
						for (auto it = multiline_string.rbegin(); it != multiline_string.rend(); ++it) {
							if (!CodeCvt::utf8_isspace(*it)) {
								found = s_cast<int>(std::distance(multiline_string.rend(), it));
								break;
							}
						}
						if (found != -1) {
							CodeCvt::utf8_trim_ws(multiline_string);
						} else {
							multiline_string.clear();
						}
						if (multiline_string.size() > 0) {
							multiline_string.push_back('\n');
						}
						start_line = false;
						startOfLine = -1;
						i++;
					}
				} else {
					CodeCvt::utf8_trim_ws(last_word);

					last_word.push_back('\n');
					multiline_string.insert(
						multiline_string.end(),
						last_word.begin(),
						last_word.end());
					last_word.clear();
					start_word = false;
					start_line = false;
					startOfWord = -1;
					startOfLine = -1;

					if (i >= stringLength) break;

					if (!startOfWord) {
						startOfWord = getLetterPosXLeft(characterItem);
						start_word = true;
					}
					if (!startOfLine) {
						startOfLine = startOfWord;
						start_line = true;
					}
					j--;
					skiped_one = true;
				}
			} else {
				skiped_one = false;
				// Character is normal.
				last_word.push_back(character);
				i++;
			}
		}

		multiline_string.insert(
			multiline_string.end(),
			last_word.begin(),
			last_word.end());

		size_t size = multiline_string.size();
		std::vector<uint32_t> str_new(size + 1);
		for (size_t i = 0; i < size; ++i) {
			str_new[i] = multiline_string[i];
		}
		str_new[str_new.size() - 1] = '\0';
		updateCharacters(str_new);
		_text = std::move(str_new);
	}

	// Step 2: Make alignment
	if (_alignment != TextAlign::Left) {
		int i = 0;
		int lineNumber = 0;
		std::vector<uint32_t> last_line;
		for (size_t ctr = 0; ctr < _text.size(); ++ctr) {
			if (_text[ctr] == '\n' || _text[ctr] == '\0') {
				float lineWidth = 0.0f;
				int line_length = s_cast<int>(last_line.size());
				// if last line is empty we must just increase lineNumber and work with next line
				if (line_length == 0) {
					lineNumber++;
					continue;
				}
				int index = i + line_length - 1 + lineNumber;
				if (index < 0) continue;
				CharItem* lastChar = _characters[index].get();
				if (!lastChar) continue;
				lineWidth = getLetterPosXRight(lastChar);

				float shift = 0;
				switch (_alignment) {
					case TextAlign::Center:
						shift = getWidth() * 0.5f - lineWidth * 0.5f;
						break;
					case TextAlign::Right:
						shift = getWidth() - lineWidth;
						break;
					default:
						break;
				}
				if (shift != 0) {
					for (int j = 0; j < line_length; j++) {
						index = i + j + lineNumber;
						if (index < 0) continue;
						CharItem* characterItem = _characters[index].get();
						if (characterItem) {
							characterItem->pos += Vec2{shift, 0.0f};
							if (characterItem->sprite) {
								characterItem->sprite->setPosition(characterItem->pos);
							}
						}
					}
				}

				i += line_length;
				lineNumber++;
				last_line.clear();
				continue;
			}
			last_line.push_back(_text[ctr]);
		}
	}
}

void Label::cleanup() {
	if (_flags.isOff(Node::Cleanup)) {
		Node::cleanup();
		_font = nullptr;
	}
}

void Label::updateVertTexCoord() {
	_quads.clear();
	_quads.reserve(_characters.size());
	uint32_t abgr = _realColor.toABGR();
	for (size_t i = 0; i < _text.size(); i++) {
		CharItem* item = _characters[i].get();
		if (item && _text[i] != '\n' && _text[i] != '\0') {
			const bgfx::TextureInfo& info = item->texture->getInfo();
			const Rect& rect = item->rect;
			float left = rect.getX() / info.width;
			float top = rect.getY() / info.height;
			float right = (rect.getX() + rect.getWidth()) / info.width;
			float bottom = (rect.getY() + rect.getHeight()) / info.height;
			SpriteQuad quad;
			quad.lt.u = left;
			quad.lt.v = top;
			quad.rt.u = right;
			quad.rt.v = top;
			quad.lb.u = left;
			quad.lb.v = bottom;
			quad.rb.u = right;
			quad.rb.v = bottom;
			quad.lt.abgr = abgr;
			quad.rt.abgr = abgr;
			quad.lb.abgr = abgr;
			quad.rb.abgr = abgr;
			_quads.push_back(quad);
		}
	}
}

void Label::updateVertPosition() {
	_quadPos.clear();
	_quadPos.reserve(_characters.size());
	for (size_t i = 0; i < _text.size(); i++) {
		CharItem* item = _characters[i].get();
		if (item && _text[i] != '\n' && _text[i] != '\0') {
			const Vec2& pos = item->pos;
			const Rect& rect = item->rect;
			float halfW = rect.getWidth() * _fontScale * 0.5f;
			float halfH = rect.getHeight() * _fontScale * 0.5f;
			float left = pos.x - halfW, right = pos.x + halfW, top = pos.y + halfH, bottom = pos.y - halfH;
			SpriteQuad::Position quadPos{{0, 0, 0, 1}, {0, 0, 0, 1}, {0, 0, 0, 1}, {0, 0, 0, 1}};
			quadPos.lt.x = left;
			quadPos.lt.y = top;
			quadPos.rt.x = right;
			quadPos.rt.y = top;
			quadPos.lb.x = left;
			quadPos.lb.y = bottom;
			quadPos.rb.x = right;
			quadPos.rb.y = bottom;
			_quadPos.push_back(quadPos);
			_flags.setOn(Label::VertexPosDirty);
		}
	}
}

void Label::updateVertColor() {
	uint32_t abgr = _realColor.toABGR();
	for (auto& quad : _quads) {
		quad.lt.abgr = abgr;
		quad.rt.abgr = abgr;
		quad.lb.abgr = abgr;
		quad.rb.abgr = abgr;
	}
}

void Label::updateRealColor3() {
	Node::updateRealColor3();
	_flags.setOn(Label::VertexColorDirty);
}

void Label::updateRealOpacity() {
	Node::updateRealOpacity();
	_flags.setOn(Label::VertexColorDirty);
}

const Matrix& Label::getWorld() {
	if (_flags.isOn(Node::WorldDirty)) {
		_flags.setOn(Label::VertexPosDirty);
	}
	return Node::getWorld();
}

void Label::render() {
	if (_font && _font->getInfo().sdf && _effect) {
		const auto& passes = _effect->getPasses();
		if (!passes.empty()) {
			Vec2 smoothing = _smooth;
			if (_flags.isOn(Label::SDFSmoothingAuto)) {
				const Matrix& world = getWorld();
				float worldScale = std::sqrt(std::abs(world.m[0] * world.m[5] - world.m[1] * world.m[4]));
				smoothing = GetSDFSmoothing(_fontScale * worldScale);
			}
			// Keep the outline inside the supported range and its lower threshold.
			// Otherwise the outline can cover the whole glyph quad.
			float outlineWidth = std::min(_outlineWidth, std::max(0.0f, smoothing.x - MinSDFSmoothingGap));
			auto pass = passes.front().get();
			const Vec4 smooth{smoothing.x, smoothing.y, outlineWidth, 0.0f};
			const Vec4 outlineColor = _outlineColor.toVec4();
			auto oldSmooth = pass->get("u_smooth"sv);
			auto oldColor = pass->get("u_outlineColor"sv);
			// Sprite batches read shared pass uniforms at submission, not when vertices are queued.
			if (!oldSmooth || oldSmooth->asVal<Vec4>() != smooth
				|| !oldColor || oldColor->asVal<Vec4>() != outlineColor) {
				SharedSpriteRenderer.render();
				pass->set("u_smooth"sv, smooth);
				pass->set("u_outlineColor"sv, outlineColor);
			}
		}
	}

	if (_flags.isOff(Label::TextBatched)) {
		Node::render();
		return;
	}

	if (_flags.isOn(Label::QuadDirty)) {
		_flags.setOff(Label::QuadDirty);
		updateVertTexCoord();
		updateVertPosition();
		_flags.setOff(Label::VertexColorDirty);
		_flags.setOn(Label::VertexPosDirty);
	}

	if (_flags.isOn(Label::VertexColorDirty)) {
		_flags.setOff(Label::VertexColorDirty);
		updateVertColor();
	}

	if (SharedView.isFrustumCulling() && !_quadPos.empty()) {
		float minX = _quadPos[0].lb.x;
		float minY = _quadPos[0].lb.y;
		float maxX = _quadPos[0].rt.x;
		float maxY = _quadPos[0].rt.y;
		for (size_t i = 1; i < _quadPos.size(); i++) {
			const SpriteQuad::Position& quadPos = _quadPos[i];
			minX = std::min(minX, quadPos.lb.x);
			minY = std::min(minY, quadPos.lb.y);
			maxX = std::max(maxX, quadPos.rt.x);
			maxY = std::max(maxY, quadPos.rt.y);
		}
		AABB aabb;
		Matrix::mulAABB(aabb, getWorld(), {
											  {minX, minY, 0},
											  {maxX, maxY, 0},
										  });
		if (!SharedDirector.isInFrustum(aabb)) {
			return;
		}
	}

	if (_flags.isOn(Label::VertexPosDirty)) {
		_flags.setOff(Label::VertexPosDirty);
		Matrix transform;
		Matrix::mulMtx(transform, SharedDirector.getViewProjection(), getWorld());
		for (size_t i = 0; i < _quadPos.size(); i++) {
			SpriteQuad& quad = _quads[i];
			SpriteQuad::Position& quadPos = _quadPos[i];
			Matrix::mulVec4(&quad.lt.x, transform, quadPos.lt);
			Matrix::mulVec4(&quad.rt.x, transform, quadPos.rt);
			Matrix::mulVec4(&quad.lb.x, transform, quadPos.lb);
			Matrix::mulVec4(&quad.rb.x, transform, quadPos.rb);
		}
	}

	uint64_t renderState = (BGFX_STATE_WRITE_RGB | BGFX_STATE_WRITE_A | BGFX_STATE_ALPHA_REF(_alphaRef) | BGFX_STATE_MSAA | _blendFunc.toValue());
	if (_flags.isOn(Label::DepthWrite)) {
		renderState |= (BGFX_STATE_WRITE_Z | BGFX_STATE_DEPTH_TEST_LESS);
	}

	SharedRendererManager.setCurrent(SharedSpriteRenderer.getTarget());

	Texture2D* lastTexture = nullptr;
	int start = 0, index = 0;
	for (size_t i = 0; i < _text.size(); i++) {
		CharItem* item = _characters[i].get();
		if (item && _text[i] != '\n' && _text[i] != '\0') {
			if (!lastTexture) lastTexture = item->texture;
			if (lastTexture != item->texture) {
				int count = index - start;
				if (count > 0) {
					SharedSpriteRenderer.push(*(_quads.data() + start), count * 4, _effect, lastTexture, renderState);
				}
				start = index;
				lastTexture = item->texture;
			}
			index++;
		}
	}
	int count = index - start;
	if (count > 0) {
		SharedSpriteRenderer.push(*(_quads.data() + start), count * 4, _effect, lastTexture, renderState);
	}

	Node::render();
}

NS_DORA_END
