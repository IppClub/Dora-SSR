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

#include "Love/LoveRuntime.h"
#include "Node/Sprite.h"
#include "Render/Renderer.h"

#include <memory>
#include <unordered_map>
#include <unordered_set>

NS_DORA_BEGIN

class AudioBus;
class AudioFile;
class AudioSource;
class Font;
class RenderTarget;
class Shader;
class SpriteEffect;
class Texture2D;
struct LoveRecordingResource;
class LoveRenderCommand;
class LovePrimitiveCommand;
class LoveGpuBufferPool;
struct LoveShaderUniformSnapshot;

class LoveNode : public Sprite, private Love::GraphicsBackend, private Love::FilesystemBackend,
	private Love::ImageBackend,
	private Love::SoundBackend,
	private Love::AudioBackend, private Love::KeyboardBackend, private Love::MouseBackend,
	private Love::JoystickBackend,
	private Love::SystemBackend
{
public:
	virtual ~LoveNode() override;
	virtual bool init() override;
	virtual void cleanup() override;
	virtual bool update(double deltaTime) override;
	virtual void render() override;

	bool restart();
	String getBootFile() const noexcept { return _bootFile; }
	String getSourceRoot() const noexcept { return _sourceRoot; }
	String getLastError() const noexcept;
	bool isRunning() const noexcept;
#if defined(DORA_WEB_LOVE_PROBE)
	static LoveNode *createProbe(String bootFile, std::string &error);
	bool hasProbeGraphicsResources() const noexcept;
	bool hasProbeAudioResources() const noexcept;
	std::size_t getProbeAudioSourceCount() const noexcept;
	std::size_t getProbePlayingAudioSourceCount() const noexcept;
	lua_State *getProbeLuaState() const noexcept;
	bool isProbeUpdating() const noexcept;
	int getProbeRuntimeStatus() const noexcept;
#endif

	CREATE_FUNC_NULLABLE(LoveNode);

protected:
	explicit LoveNode(String bootFile);

private:
	friend class Director;
	static LoveNode* createWithError(String bootFile, std::string& error);
	bool restartInstance(bool manageUpdateSchedule);
	bool loadBoot();
	bool extractLovePackage(std::string &mainFile, std::string &error);
	void clearLovePackage();
	bool setupSurface(int width, int height);
	void setupInputHandlers();
	void closeStoppedInstance();
	void clearInstanceResources();
	void focusInput();
	void releaseInputFocus();
	void applyMouseSettings();
	void resetHostMouseSettings();
	void handleKeyboardEvent(Event *event);
	void handlePointerEvent(Event *event);
	void handleControllerEvent(Event *event);
	bool reportError(String phase, const std::string &error);
	virtual void beginFrame() override;
	virtual bool clear(const Love::GraphicsBackend::ClearRequest &request,
		std::string &error) override;
	virtual bool rectangle(bool fill, float x, float y, float width, float height,
		float lineWidth, Love::GraphicsBackend::LineStyle lineStyle,
		Love::GraphicsBackend::LineJoin lineJoin, float red, float green, float blue,
		float alpha, std::string &error) override;
	virtual bool circle(bool fill, float x, float y, float radius,
		float lineWidth, Love::GraphicsBackend::LineStyle lineStyle,
		Love::GraphicsBackend::LineJoin lineJoin, float red, float green, float blue,
		float alpha, std::string &error) override;
	virtual bool line(const std::vector<float> &points,
		const Love::GraphicsBackend::Transform2D &transform, float lineWidth,
		Love::GraphicsBackend::LineStyle lineStyle, Love::GraphicsBackend::LineJoin lineJoin,
		float red, float green, float blue, float alpha, std::string &error) override;
	virtual bool polygon(bool fill, const std::vector<float> &points,
		const Love::GraphicsBackend::Transform2D &transform, float lineWidth,
		Love::GraphicsBackend::LineStyle lineStyle, Love::GraphicsBackend::LineJoin lineJoin,
		float red, float green, float blue, float alpha, std::string &error) override;
	virtual bool points(const std::vector<float> &points, float pointSize,
		float red, float green, float blue, float alpha, std::string &error) override;
	virtual Love::GraphicsBackend::ImageHandle newImage(const std::string &filename, std::string &error) override;
	virtual Love::GraphicsBackend::ImageHandle newImage(Love::GraphicsBackend::TextureType type,
		int width, int height, int slices, std::span<const std::uint8_t> rgba8,
		std::string &error) override;
	virtual Love::GraphicsBackend::ImageHandle newImage(Love::GraphicsBackend::TextureType type,
		std::span<const Love::GraphicsBackend::ImageLevel> levels, std::string &error) override;
	virtual Love::GraphicsBackend::ImageHandle newCompressedImage(std::string_view format,
		int width, int height, int mipmapCount, std::span<const std::uint8_t> data,
		std::string &error) override;
	virtual Love::GraphicsBackend::ImageHandle newCompressedImage(
		Love::GraphicsBackend::TextureType type, std::string_view format,
		std::span<const Love::GraphicsBackend::CompressedImageLevel> levels,
		std::string &error) override;
	virtual void releaseImage(Love::GraphicsBackend::ImageHandle image) override;
	virtual bool updateImage(Love::GraphicsBackend::ImageHandle image, int width, int height,
		std::span<const std::uint8_t> rgba8, std::string &error) override;
	virtual bool replaceImagePixels(Love::GraphicsBackend::ImageHandle image, int slice, int mipmap,
		int x, int y, int width, int height,
		std::span<const std::uint8_t> rgba8, std::string &error) override;
	virtual int getImageWidth(Love::GraphicsBackend::ImageHandle image) const override;
	virtual int getImageHeight(Love::GraphicsBackend::ImageHandle image) const override;
	virtual Love::GraphicsBackend::TextureType getImageTextureType(
		Love::GraphicsBackend::ImageHandle image) const override;
	virtual int getImageSliceCount(Love::GraphicsBackend::ImageHandle image) const override;
	virtual void drawImage(Love::GraphicsBackend::ImageHandle image,
		float sourceX, float sourceY, float sourceWidth, float sourceHeight,
		float a, float b, float c, float d, float tx, float ty, float originX, float originY,
		float red, float green, float blue, float alpha,
		Love::GraphicsBackend::TextureFilter filter,
		Love::GraphicsBackend::TextureWrap wrapU,
		Love::GraphicsBackend::TextureWrap wrapV) override;
	virtual bool drawImageLayer(Love::GraphicsBackend::ImageHandle image, int layer,
		float sourceX, float sourceY, float sourceWidth, float sourceHeight,
		float a, float b, float c, float d, float tx, float ty, float originX, float originY,
		float red, float green, float blue, float alpha,
		Love::GraphicsBackend::TextureFilter filter,
		Love::GraphicsBackend::TextureWrap wrapU,
		Love::GraphicsBackend::TextureWrap wrapV, std::string &error) override;
	virtual Love::GraphicsBackend::CanvasHandle newCanvas(int width, int height,
		const Love::GraphicsBackend::CanvasSettings &settings, std::string &error) override;
	virtual bool isCanvasFormatSupported(std::string_view format, bool readable) const override;
	virtual void releaseCanvas(Love::GraphicsBackend::CanvasHandle canvas) override;
	virtual int getCanvasWidth(Love::GraphicsBackend::CanvasHandle canvas) const override;
	virtual int getCanvasHeight(Love::GraphicsBackend::CanvasHandle canvas) const override;
	virtual bool readCanvas(Love::GraphicsBackend::CanvasHandle canvas, int slice, int mipmap,
		int x, int y,
		int width, int height, std::vector<std::uint8_t> &pixels, std::string &error) override;
	virtual bool generateCanvasMipmaps(Love::GraphicsBackend::CanvasHandle canvas,
		std::string &error) override;
	virtual bool setCanvases(std::span<const Love::GraphicsBackend::CanvasHandle> canvases,
		Love::GraphicsBackend::CanvasHandle depthStencil, bool depth, bool stencil,
		std::string &error) override;
	virtual bool setCanvasTargets(std::span<const Love::GraphicsBackend::CanvasTarget> canvases,
		const Love::GraphicsBackend::CanvasTarget *depthStencil, bool depth, bool stencil,
		std::string &error) override;
	virtual void drawCanvas(Love::GraphicsBackend::CanvasHandle canvas,
		float sourceX, float sourceY, float sourceWidth, float sourceHeight,
		float a, float b, float c, float d, float tx, float ty, float originX, float originY,
		float red, float green, float blue, float alpha,
		Love::GraphicsBackend::TextureFilter filter,
		Love::GraphicsBackend::TextureWrap wrapU,
		Love::GraphicsBackend::TextureWrap wrapV) override;
	virtual bool drawCanvasLayer(Love::GraphicsBackend::CanvasHandle canvas, int layer,
		float sourceX, float sourceY, float sourceWidth, float sourceHeight,
		float a, float b, float c, float d, float tx, float ty, float originX, float originY,
		float red, float green, float blue, float alpha,
		Love::GraphicsBackend::TextureFilter filter,
		Love::GraphicsBackend::TextureWrap wrapU,
		Love::GraphicsBackend::TextureWrap wrapV, std::string &error) override;
	virtual bool drawMesh(std::span<const Love::GraphicsBackend::MeshVertex> vertices,
		std::span<const Love::GraphicsBackend::MeshAttributeData> attributes,
		std::span<const std::uint32_t> indices, std::string_view drawMode,
		Love::GraphicsBackend::ImageHandle image, Love::GraphicsBackend::CanvasHandle canvas,
		float pointSize, Love::GraphicsBackend::TextureFilter filter,
		Love::GraphicsBackend::TextureWrap wrapU, Love::GraphicsBackend::TextureWrap wrapV,
		std::string &error, int instanceCount = 1) override;
	virtual bool drawMeshBuffer(
		const std::shared_ptr<const Love::GraphicsBackend::MeshBuffer> &buffer,
		std::string_view drawMode, Love::GraphicsBackend::ImageHandle image,
		Love::GraphicsBackend::CanvasHandle canvas, float pointSize,
		Love::GraphicsBackend::TextureFilter filter,
		Love::GraphicsBackend::TextureWrap wrapU, Love::GraphicsBackend::TextureWrap wrapV,
		const Love::GraphicsBackend::Transform2D &transform,
		const std::array<float, 4> &color, std::string &error,
		int instanceCount = 1) override;
	virtual Love::GraphicsBackend::ShaderHandle newShader(std::string_view vertexSource,
		std::string_view pixelSource, std::string &warnings, std::string &error) override;
	virtual void releaseShader(Love::GraphicsBackend::ShaderHandle shader) override;
	virtual bool hasShaderUniform(Love::GraphicsBackend::ShaderHandle shader,
		std::string_view name) const override;
	virtual bool getShaderUniformInfo(Love::GraphicsBackend::ShaderHandle shader,
		std::string_view name, Love::GraphicsBackend::ShaderUniformInfo &info) const override;
	virtual bool sendShaderFloats(Love::GraphicsBackend::ShaderHandle shader,
		std::string_view name, std::span<const float> values, bool colors,
		std::string &error) override;
	virtual bool sendShaderTextures(Love::GraphicsBackend::ShaderHandle shader,
		std::string_view name, std::span<const Love::GraphicsBackend::ShaderTexture> textures,
		std::string &error) override;
	virtual bool setShader(Love::GraphicsBackend::ShaderHandle shader, std::string &error) override;
	virtual bool validateShaderDraw(std::string &error,
		Love::GraphicsBackend::TextureType mainTextureType
			= Love::GraphicsBackend::TextureType::Texture2D) const override;
	virtual bool supportsMeshInstancing(Love::GraphicsBackend::ShaderHandle shader,
		std::size_t perInstanceAttributeCount) const override;
	virtual bool requiresMeshInstancing(
		Love::GraphicsBackend::ShaderHandle shader) const override;
	virtual bool requiresMeshVertexID(
		Love::GraphicsBackend::ShaderHandle shader) const override;
	virtual Love::GraphicsBackend::FontHandle newFont(const std::string &filename, int size, std::string &error) override;
	virtual Love::GraphicsBackend::FontHandle newFont(std::span<const std::uint8_t> bytes,
		int size, float dpiScale, bool monochrome, std::string &error) override;
	virtual Love::GraphicsBackend::FontHandle newImageFont(int width, int height,
		std::span<const std::uint8_t> rgba8,
		std::span<const Love::GraphicsBackend::ImageFontGlyph> glyphs, float dpiScale,
		Love::GraphicsBackend::TextureFilter filter, std::string &error) override;
	virtual Love::GraphicsBackend::FontHandle newBMFont(
		std::span<const Love::GraphicsBackend::BMFontPage> pages,
		std::span<const Love::GraphicsBackend::BMFontGlyph> glyphs, int lineHeight,
		int baseline, float dpiScale, Love::GraphicsBackend::TextureFilter filter,
		std::string &error) override;
	virtual void releaseFont(Love::GraphicsBackend::FontHandle font) override;
	virtual float getFontWidth(Love::GraphicsBackend::FontHandle font, std::string_view text) const override;
	virtual float getFontGlyphSpacing(Love::GraphicsBackend::FontHandle font,
		std::uint32_t codepoint) const override;
	virtual float getFontHeight(Love::GraphicsBackend::FontHandle font) const override;
	virtual float getFontBaseline(Love::GraphicsBackend::FontHandle font) const override;
	virtual float getFontAscent(Love::GraphicsBackend::FontHandle font) const override;
	virtual float getFontDescent(Love::GraphicsBackend::FontHandle font) const override;
	virtual bool hasFontGlyph(Love::GraphicsBackend::FontHandle font, std::uint32_t codepoint) const override;
	virtual float getFontKerning(Love::GraphicsBackend::FontHandle font, std::uint32_t left,
		std::uint32_t right) const override;
	virtual bool setFontFallbacks(Love::GraphicsBackend::FontHandle font,
		std::span<const Love::GraphicsBackend::FontHandle> fallbacks, std::string &error) override;
	virtual void setFontLineHeight(Love::GraphicsBackend::FontHandle font, float lineHeight) override;
	virtual float getFontLineHeight(Love::GraphicsBackend::FontHandle font) const override;
	virtual void setFontFilter(Love::GraphicsBackend::FontHandle font,
		Love::GraphicsBackend::TextureFilter minFilter,
		Love::GraphicsBackend::TextureFilter magFilter) override;
	virtual float getFontWrap(Love::GraphicsBackend::FontHandle font, std::string_view text, float limit,
		std::vector<std::string> &lines) const override;
	virtual void drawText(Love::GraphicsBackend::FontHandle font, std::string_view text,
		float wrapLimit, std::string_view align,
		float a, float b, float c, float d, float tx, float ty, float originX, float originY,
		float red, float green, float blue, float alpha) override;
	virtual bool setBlendMode(std::string_view mode, std::string_view alphaMode, std::string &error) override;
	virtual void setScissor(std::optional<::love::Rect> rect) override;
	virtual void setColorMask(bool red, bool green, bool blue, bool alpha) override;
	virtual void setDepthMode(std::string_view compare, bool write) override;
	virtual void setMeshCullMode(std::string_view mode, std::string_view winding) override;
	virtual void setWireframe(bool enabled) override;
	virtual bool clearStencil(int value, std::string &error) override;
	virtual bool beginStencilWrite(std::string_view action, int value, std::string &error) override;
	virtual void endStencilWrite() override;
	virtual void setStencilTest(std::string_view compare, int value) override;
	virtual bool setStencilMode(std::string_view mode, int value, std::string &error) override;
	virtual bool setMode(int width, int height, std::string &error) override;
	virtual bool hasWindowFocus() const override;
	virtual bool hasWindowMouseFocus() const override;
	virtual bool isWindowVisible() const override;
	virtual void endFrame() override;
	virtual int getPixelWidth() const override;
	virtual int getPixelHeight() const override;
	virtual Love::GraphicsBackend::Capabilities getCapabilities() const override;
	virtual Love::GraphicsBackend::TextureTypes getTextureTypes() const override;
	virtual bool isImageFormatSupported(std::string_view format) const override;
	virtual Love::GraphicsBackend::RendererInfo getRendererInfo() const override;
	virtual Love::GraphicsBackend::SystemLimits getSystemLimits() const override;
	virtual Love::GraphicsBackend::Stats getStats() const override;
	virtual bool requestScreenshot(std::uint64_t requestId, std::string &error) override;
	virtual bool exist(const std::string &path) const override;
	virtual bool isFolder(const std::string &path) const override;
	virtual bool load(const std::string &path, std::string &data, std::string &error) const override;
	virtual bool save(const std::string &path, std::string_view data, std::string &error) override;
	virtual bool createFolder(const std::string &path, std::string &error) override;
	virtual bool remove(const std::string &path, std::string &error) override;
	virtual std::optional<std::uint64_t> getFileSize(const std::string &path) const override;
	virtual std::vector<std::string> getDirectoryItems(const std::string &path) const override;
	virtual std::string getExecutablePath() const override;
	virtual bool mountArchive(std::string_view archiveName, std::string_view data,
		std::string &mountedRoot, std::string &error) override;
	virtual void unmountArchive(const std::string &mountedRoot) override;
	virtual bool decodeImage(std::string_view encoded, int &width, int &height,
		std::vector<std::uint8_t> &rgba8, std::string &error) override;
	virtual bool decodeCompressedImage(std::string_view encoded,
		Love::ImageBackend::CompressedImage &image, std::string &error) override;
	virtual bool encodeImage(std::string_view format, int width, int height,
		std::span<const std::uint8_t> rgba8, std::vector<std::uint8_t> &encoded,
		std::string &error) override;
	virtual bool decodeSound(std::string_view encoded, int &sampleRate, int &channels,
		std::vector<float> &samples, std::string &error) override;
	virtual Love::AudioBackend::SourceHandle newSource(const std::string &filename,
		std::string_view sourceType, std::string &error) override;
	virtual Love::AudioBackend::SourceHandle newSourceFromSoundData(std::string_view pcm,
		int sampleRate, int bitDepth, int channels, std::string &error) override;
	virtual Love::AudioBackend::SourceHandle newQueueableSource(int sampleRate, int bitDepth,
		int channels, int buffers, std::string &error) override;
	virtual Love::AudioBackend::SourceHandle cloneSource(
		Love::AudioBackend::SourceHandle source, std::string &error) override;
	virtual bool queueSource(Love::AudioBackend::SourceHandle source, std::string_view pcm,
		int sampleRate, int bitDepth, int channels, std::string &error) override;
	virtual int getSourceFreeBufferCount(
		Love::AudioBackend::SourceHandle source) const override;
	virtual void releaseSource(Love::AudioBackend::SourceHandle source) override;
	virtual bool playSource(Love::AudioBackend::SourceHandle source) override;
	virtual void pauseSource(Love::AudioBackend::SourceHandle source, bool paused) override;
	virtual void stopSource(Love::AudioBackend::SourceHandle source) override;
	virtual bool isSourcePlaying(Love::AudioBackend::SourceHandle source) const override;
	virtual bool isSourcePaused(Love::AudioBackend::SourceHandle source) const override;
	virtual void setSourceLooping(Love::AudioBackend::SourceHandle source, bool looping) override;
	virtual bool isSourceLooping(Love::AudioBackend::SourceHandle source) const override;
	virtual void setSourceVolume(Love::AudioBackend::SourceHandle source, float volume) override;
	virtual float getSourceVolume(Love::AudioBackend::SourceHandle source) const override;
	virtual void setSourcePitch(Love::AudioBackend::SourceHandle source, float pitch) override;
	virtual float getSourcePitch(Love::AudioBackend::SourceHandle source) const override;
	virtual void seekSource(Love::AudioBackend::SourceHandle source, double seconds) override;
	virtual double tellSource(Love::AudioBackend::SourceHandle source) const override;
	virtual double getSourceDuration(Love::AudioBackend::SourceHandle source) const override;
	virtual double getSourceSampleRate(Love::AudioBackend::SourceHandle source) const override;
	virtual double getSourceSampleCount(Love::AudioBackend::SourceHandle source) const override;
	virtual int getSourceChannelCount(Love::AudioBackend::SourceHandle source) const override;
	virtual void setSourcePosition(Love::AudioBackend::SourceHandle source,
		float x, float y, float z) override;
	virtual void getSourcePosition(Love::AudioBackend::SourceHandle source,
		float &x, float &y, float &z) const override;
	virtual void setSourceVelocity(Love::AudioBackend::SourceHandle source,
		float x, float y, float z) override;
	virtual void getSourceVelocity(Love::AudioBackend::SourceHandle source,
		float &x, float &y, float &z) const override;
	virtual void setSourceDirection(Love::AudioBackend::SourceHandle source,
		float x, float y, float z) override;
	virtual void getSourceDirection(Love::AudioBackend::SourceHandle source,
		float &x, float &y, float &z) const override;
	virtual void setSourceCone(Love::AudioBackend::SourceHandle source,
		float innerAngle, float outerAngle, float outerVolume, float outerHighGain) override;
	virtual void getSourceCone(Love::AudioBackend::SourceHandle source,
		float &innerAngle, float &outerAngle, float &outerVolume,
		float &outerHighGain) const override;
	virtual void setSourceAirAbsorption(Love::AudioBackend::SourceHandle source,
		float factor) override;
	virtual float getSourceAirAbsorption(Love::AudioBackend::SourceHandle source) const override;
	virtual void setSourceVolumeLimits(Love::AudioBackend::SourceHandle source,
		float minVolume, float maxVolume) override;
	virtual void getSourceVolumeLimits(Love::AudioBackend::SourceHandle source,
		float &minVolume, float &maxVolume) const override;
	virtual void setSourceRelative(Love::AudioBackend::SourceHandle source, bool relative) override;
	virtual bool isSourceRelative(Love::AudioBackend::SourceHandle source) const override;
	virtual void setSourceAttenuationDistances(Love::AudioBackend::SourceHandle source,
		float referenceDistance, float maxDistance) override;
	virtual void getSourceAttenuationDistances(Love::AudioBackend::SourceHandle source,
		float &referenceDistance, float &maxDistance) const override;
	virtual void setSourceRolloff(Love::AudioBackend::SourceHandle source, float rolloff) override;
	virtual float getSourceRolloff(Love::AudioBackend::SourceHandle source) const override;
	virtual void setInstanceVolume(float volume) override;
	virtual bool setMixWithSystem(bool mix) override;
	virtual void setListenerPosition(float x, float y, float z) override;
	virtual void getListenerPosition(float &x, float &y, float &z) const override;
	virtual void setListenerOrientation(float forwardX, float forwardY, float forwardZ,
		float upX, float upY, float upZ) override;
	virtual void getListenerOrientation(float &forwardX, float &forwardY, float &forwardZ,
		float &upX, float &upY, float &upZ) const override;
	virtual void setListenerVelocity(float x, float y, float z) override;
	virtual void getListenerVelocity(float &x, float &y, float &z) const override;
	virtual void setDopplerScale(float scale) override;
	virtual float getDopplerScale() const override;
	virtual void setDistanceModel(std::string_view model) override;
	virtual std::string getDistanceModel() const override;
	virtual bool isEffectsSupported() const override;
	virtual int getMaxSceneEffects() const override;
	virtual int getMaxSourceEffects() const override;
	virtual bool setEffect(std::string_view name,
		const Love::AudioBackend::EffectSettings *effect, std::string &error) override;
	virtual bool setSourceFilter(Love::AudioBackend::SourceHandle source,
		const Love::AudioBackend::FilterSettings *filter, std::string &error) override;
	virtual bool setSourceEffect(Love::AudioBackend::SourceHandle source, std::string_view name,
		const Love::AudioBackend::FilterSettings *filter, bool enabled, std::string &error) override;
	virtual std::vector<std::string> getRecordingDeviceNames() const override;
	virtual Love::AudioBackend::RecordingHandle startRecording(std::string_view deviceName,
		int maxSamples, int sampleRate, int bitDepth, int channels, std::string &error) override;
	virtual void stopRecording(Love::AudioBackend::RecordingHandle recording) override;
	virtual int getRecordingSampleCount(
		Love::AudioBackend::RecordingHandle recording) const override;
	virtual bool getRecordingData(Love::AudioBackend::RecordingHandle recording,
		std::vector<std::uint8_t> &pcm, std::string &error) override;
	virtual void setTextInput(bool enabled, bool hasRectangle,
		float x, float y, float width, float height) override;
	virtual std::string getScancodeFromKey(std::string_view key) const override;
	virtual std::string getKeyFromScancode(std::string_view scancode) const override;
	virtual bool hasScreenKeyboard() const override;
	virtual void setMousePosition(float x, float y) override;
	virtual void setMouseVisible(bool visible) override;
	virtual void setMouseGrabbed(bool grabbed) override;
	virtual bool setMouseRelativeMode(bool relative) override;
	virtual Love::MouseBackend::CursorHandle createImageCursor(int width, int height,
		std::span<const std::uint8_t> rgba8, int hotX, int hotY, std::string &error) override;
	virtual Love::MouseBackend::CursorHandle createSystemCursor(
		std::string_view type, std::string &error) override;
	virtual void releaseCursor(Love::MouseBackend::CursorHandle handle) override;
	virtual void setMouseCursor(Love::MouseBackend::CursorHandle handle) override;
	virtual bool isMouseCursorSupported() const override;
	virtual Love::JoystickBackend::DeviceInfo getJoystickInfo(int id) const override;
	virtual float getJoystickAxis(int id, int axis) const override;
	virtual int getJoystickHat(int id, int hat) const override;
	virtual bool isJoystickButtonDown(int id, int button) const override;
	virtual bool setJoystickVibration(int id, float left, float right, double duration) override;
	virtual bool setGamepadMapping(std::string_view guid, std::string_view gamepadInput,
		std::string_view inputType, int index, std::string_view hat, std::string &error) override;
	virtual bool loadGamepadMappings(std::string_view mappings, std::string &error) override;
	virtual std::string saveGamepadMappings() const override;
	virtual std::string getGamepadMappingString(std::string_view guid) const override;
	virtual std::optional<Love::JoystickBackend::GamepadMapping> getJoystickGamepadMapping(int id,
		std::string_view gamepadInput) const override;
	virtual std::string getJoystickGamepadMappingString(int id) const override;
	virtual std::string getOS() const override;
	virtual int getProcessorCount() const override;
	virtual bool setClipboardText(std::string_view text, std::string &error) override;
	virtual bool getClipboardText(std::string &text, std::string &error) const override;
	virtual Love::SystemBackend::PowerInfo getPowerInfo() const override;
	virtual bool openURL(std::string_view url, std::string &error) override;
	virtual void vibrate(double seconds) override;
	virtual bool hasBackgroundMusic() const override;
	LovePrimitiveCommand *ensurePrimitiveCommand(std::size_t requiredVertices = 0);
	void recordCommand(LoveRenderCommand* command);
	void recordCommand(LoveRenderCommand* command,
		std::optional<RendererManager::ScissorState> scissor,
		uint32_t stencil, uint64_t renderState);
	std::shared_ptr<LoveShaderUniformSnapshot> captureLoveShaderSnapshot() const;
	std::optional<RendererManager::ScissorState> getCommandScissor() const;
	void beginCommandSegment();
	void beginRenderPass(uint16_t clearFlags, Color clearColor, uint8_t stencil = 0,
		float depth = 1.0f);
	void markRenderCommand(bool batched = false);
	void trimFileImageCache();
	int getActivePixelHeight() const;
	RenderTarget* getActiveRenderTarget() const;
	void drawTexture(Texture2D *texture,
		float sourceX, float sourceY, float sourceWidth, float sourceHeight,
		float a, float b, float c, float d, float tx, float ty, float originX, float originY,
		float red, float green, float blue, float alpha,
		Love::GraphicsBackend::TextureFilter filter,
		Love::GraphicsBackend::TextureWrap wrapU,
		Love::GraphicsBackend::TextureWrap wrapV);
	Texture2D* ensureWhiteTexture(std::string &error);
	Love::GraphicsBackend::ShaderHandle ensureArrayTextureShader(std::string &error);
	bool drawShaderPrimitive(std::span<const Vec2> vertices, bool fill, bool closed,
		float lineWidth, Color color, std::string &error);
	bool drawPolyline(std::span<const Vec2> vertices, bool closed, float lineWidth,
		Love::GraphicsBackend::LineStyle lineStyle, Love::GraphicsBackend::LineJoin lineJoin,
		const Love::GraphicsBackend::Transform2D &transform, Color color, std::string &error);
	bool drawShaderPoints(std::span<const Vec2> points, float pointSize,
		Color color, std::string &error);
	bool drawMeshTransformed(std::span<const Love::GraphicsBackend::MeshVertex> vertices,
		std::span<const Love::GraphicsBackend::MeshAttributeData> attributes,
		std::span<const std::uint32_t> indices, std::string_view drawMode,
		Love::GraphicsBackend::ImageHandle image, Love::GraphicsBackend::CanvasHandle canvas,
		float pointSize, Love::GraphicsBackend::TextureFilter filter,
		Love::GraphicsBackend::TextureWrap wrapU, Love::GraphicsBackend::TextureWrap wrapV,
		const Love::GraphicsBackend::Transform2D &transform,
		const std::array<float, 4> &color, std::string &error, int instanceCount);

	std::string _bootFile;
	std::string _sourceRoot;
	std::string _lastError;
	std::string _packageRoot;
	bool _packageRootIsCache = false;
	std::unordered_set<std::string> _mountedArchiveRoots;
	Own<Love::LoveRuntime> _runtime;
	Ref<RenderTarget> _renderTarget;
	std::shared_ptr<LoveGpuBufferPool> _gpuBufferPool;
	LovePrimitiveCommand *_primitiveCommand = nullptr;
	std::size_t _commandSegment = 0;
	std::optional<RendererManager::ScissorState> _commandScissor;
	uint32_t _commandStencilState = BGFX_STENCIL_NONE;
	uint64_t _commandRenderState = BGFX_STATE_WRITE_RGB | BGFX_STATE_WRITE_A;
	struct ImageResource
	{
		Ref<Texture2D> texture;
		Love::GraphicsBackend::TextureType type = Love::GraphicsBackend::TextureType::Texture2D;
		int slices = 1;
		std::vector<Ref<Texture2D>> layerTextures;
		std::shared_ptr<std::vector<std::uint8_t>> sharedFilePixels;
		bool copyOnWrite = false;
		std::string fileCacheKey;
	};
	std::unordered_map<Love::GraphicsBackend::ImageHandle, ImageResource> _images;
	struct CachedFileImage
	{
		Ref<Texture2D> texture;
		std::shared_ptr<std::vector<std::uint8_t>> pixels;
		std::size_t memoryBytes = 0;
		std::uint64_t lastUse = 0;
	};
	std::unordered_map<std::string, CachedFileImage> _fileImages;
	std::uint64_t _fileImageUseCounter = 0;
	Ref<Texture2D> _whiteTexture;
	Love::GraphicsBackend::ShaderHandle _arrayTextureShader = 0;
	struct ShaderUniform
	{
		std::string gpuName;
		Love::GraphicsBackend::ShaderUniformType type = Love::GraphicsBackend::ShaderUniformType::Float;
		Love::GraphicsBackend::TextureType textureType = Love::GraphicsBackend::TextureType::Texture2D;
		int components = 4;
		int count = 1;
		int samplerSlot = 0;
		std::vector<Vec4> vectorValues;
		std::vector<Matrix> matrixValues;
		std::vector<Ref<Texture2D>> textureValues;
		std::vector<uint32_t> textureFlags;
		std::vector<float> initialValues;
		bool hasInitialValue = false;
	};
	struct ShaderResource
	{
		struct Attribute
		{
			bgfx::Attrib::Enum semantic = bgfx::Attrib::TexCoord1;
			int components = 4;
			int selectorIndex = -1;
		};
		Ref<Shader> vertex;
		Ref<Shader> fragment;
		Ref<SpriteEffect> effect;
		Ref<Shader> instancedVertex;
		Ref<SpriteEffect> instancedEffect;
		std::unordered_map<std::string, ShaderUniform> uniforms;
		std::unordered_map<std::string, Attribute> attributes;
		std::unordered_map<std::string, Attribute> instancedAttributes;
		bool usesInstanceID = false;
		bool usesVertexID = false;
		bool hasMainTexture = false;
		Love::GraphicsBackend::TextureType mainTextureType
			= Love::GraphicsBackend::TextureType::Texture2D;
		bgfx::Attrib::Enum mainTextureLayerSemantic = bgfx::Attrib::Count;
		bgfx::Attrib::Enum vertexIDSemantic = bgfx::Attrib::Count;
		bgfx::Attrib::Enum instancedVertexIDSemantic = bgfx::Attrib::Count;
		std::unordered_map<std::string, Love::GraphicsBackend::CanvasHandle> samplerCanvases;
		int colorOutputs = 1;
	};
	void clearShaderSamplerBindings(ShaderResource &shader);
	std::unordered_map<Love::GraphicsBackend::ShaderHandle, ShaderResource> _shaders;
	std::vector<ShaderResource> _retiredShaders;
	Love::GraphicsBackend::ShaderHandle _activeShader = 0;
	struct CanvasResource
	{
		Ref<RenderTarget> target;
		Ref<Texture2D> texture;
		int msaa = 0;
		bool readable = true;
		bool depthStencil = false;
		std::string format = "rgba8";
		Love::GraphicsBackend::TextureType type = Love::GraphicsBackend::TextureType::Texture2D;
		int slices = 1;
		int mipmapCount = 1;
		std::string mipmapMode = "none";
		std::map<std::pair<int, int>, Ref<RenderTarget>> targets;
		Ref<RenderTarget> mipmapTarget;
	};
	struct RenderPass
	{
		Ref<RenderTarget> target;
		std::vector<std::unique_ptr<LoveRenderCommand>> commands;
		Color clearColor;
		uint16_t clearFlags = 0;
		uint8_t stencil = 0;
		float depth = 1.0f;
		bool hasCommands = false;
	};
	std::unordered_map<Love::GraphicsBackend::CanvasHandle, CanvasResource> _canvases;
	std::map<std::vector<Love::GraphicsBackend::CanvasTarget>, Ref<RenderTarget>> _canvasTargets;
	std::vector<RenderPass> _renderPasses;
	std::unordered_set<Love::GraphicsBackend::CanvasHandle> _pendingCanvasMipmaps;
	std::vector<Love::GraphicsBackend::CanvasHandle> _activeCanvases;
	std::vector<Love::GraphicsBackend::CanvasTarget> _activeCanvasTargets;
	Love::GraphicsBackend::CanvasHandle _activeCanvasDepthStencil = 0;
	Love::GraphicsBackend::CanvasHandle _activeCanvas = 0;
	Ref<RenderTarget> _activeCanvasTarget;
	bool _activeCanvasDepth = false;
	bool _activeCanvasStencil = false;
	bool _stencilWriting = false;
	std::string _stencilAction = "replace";
	int _stencilWriteValue = 1;
	std::string _stencilCompare = "always";
	int _stencilTestValue = 0;
	bool _graphicsFrameActive = false;
	bool _loggedFirstRenderSubmission = false;
	Love::GraphicsBackend::Stats _graphicsStats;
	LoveRenderCommand *_imageBatchCommand = nullptr;
	Texture2D *_spriteBatchTexture = nullptr;
	std::size_t _spriteBatchCommandSegment = 0;
	Love::GraphicsBackend::TextureFilter _spriteBatchFilter = Love::GraphicsBackend::TextureFilter::Linear;
	Love::GraphicsBackend::TextureWrap _spriteBatchWrapU = Love::GraphicsBackend::TextureWrap::Clamp;
	Love::GraphicsBackend::TextureWrap _spriteBatchWrapV = Love::GraphicsBackend::TextureWrap::Clamp;
	std::string _spriteBatchBlendMode;
	std::string _spriteBatchBlendAlphaMode;
	std::vector<std::uint64_t> _pendingScreenshotRequests;
	std::uint64_t _runtimeGeneration = 0;
	struct FontResource
	{
		struct ImageGlyph
		{
			int page = 0;
			int x = 0;
			int y = 0;
			int width = 0;
			int height = 0;
			int advance = 0;
			int bearingX = 0;
			int bearingY = 0;
		};
		std::string filename;
		int size = 12;
		Ref<Font> font;
		std::vector<Ref<Texture2D>> imageTextures;
		std::unordered_map<std::uint32_t, ImageGlyph> imageGlyphs;
		float dpiScale = 1.0f;
		int baseline = 0;
		Love::GraphicsBackend::TextureFilter minFilter = Love::GraphicsBackend::TextureFilter::Linear;
		Love::GraphicsBackend::TextureFilter magFilter = Love::GraphicsBackend::TextureFilter::Linear;
		std::vector<Love::GraphicsBackend::FontHandle> fallbacks;
		float lineHeight = 1.0f;
	};
	float getLoveFontScale(const FontResource &resource) const;
	std::unordered_map<Love::GraphicsBackend::FontHandle, FontResource> _fonts;
	struct AudioResource
	{
		Ref<AudioSource> node;
		Ref<AudioFile> file;
		Ref<AudioBus> effectsBus;
		bool queueable = false;
		double position = 0.0;
		std::array<float, 3> spatialPosition{0.0f, 0.0f, 0.0f};
		std::array<float, 3> velocity{0.0f, 0.0f, 0.0f};
		std::array<float, 3> direction{0.0f, 0.0f, 0.0f};
		float coneInnerAngle = 6.28318530717958647692f;
		float coneOuterAngle = 6.28318530717958647692f;
		float coneOuterVolume = 0.0f;
		float coneOuterHighGain = 1.0f;
		float airAbsorptionFactor = 0.0f;
		float minVolume = 0.0f;
		float maxVolume = 1.0f;
		bool relative = false;
		float referenceDistance = 1.0f;
		float maxDistance = 1000000.0f;
		float rolloff = 1.0f;
		std::optional<Love::AudioBackend::FilterSettings> filter;
		std::map<std::string, std::optional<Love::AudioBackend::FilterSettings>> effects;
	};
	bool refreshAudioFilters(AudioResource &resource, std::string &error);
	std::unordered_map<Love::AudioBackend::SourceHandle, AudioResource> _audioSources;
	std::unordered_map<Love::AudioBackend::RecordingHandle,
		std::unique_ptr<LoveRecordingResource>> _audioRecordings;
	std::map<std::string, Love::AudioBackend::EffectSettings> _audioEffects;
	Ref<AudioBus> _audioBus;
	std::unordered_set<std::string> _hostPressedKeys;
	std::unordered_map<int, std::unordered_set<std::string>> _hostPressedControllerButtons;
	std::unordered_map<int, std::unordered_set<std::string>> _hostActiveControllerAxes;
	std::unordered_map<int, std::unordered_set<int>> _hostPressedJoystickButtons;
	std::unordered_map<int, std::unordered_set<int>> _hostActiveJoystickAxes;
	std::unordered_map<int, std::unordered_set<int>> _hostActiveJoystickHats;
	std::unordered_map<Love::MouseBackend::CursorHandle, void *> _mouseCursors;
	bool _textInputRequested = true;
	bool _screenKeyboardRequested = false;
	bool _hasTextInputRectangle = false;
	Rect _textInputRectangle;
	Love::GraphicsBackend::ImageHandle _nextImageHandle = 1;
	Love::GraphicsBackend::CanvasHandle _nextCanvasHandle = 1;
	Love::GraphicsBackend::FontHandle _nextFontHandle = 1;
	Love::GraphicsBackend::ShaderHandle _nextShaderHandle = 1;
	Love::AudioBackend::SourceHandle _nextAudioSourceHandle = 1;
	Love::AudioBackend::RecordingHandle _nextAudioRecordingHandle = 1;
	Love::MouseBackend::CursorHandle _nextMouseCursorHandle = 1;
	Color _clearColor = Color(0xff000000);
	std::string _blendMode = "alpha";
	std::string _blendAlphaMode = "alphamultiply";
	std::optional<::love::Rect> _scissor;
	bool _colorMask[4] = {true, true, true, true};
	std::string _depthCompare = "always";
	bool _depthWrite = false;
	std::string _meshCullMode = "none";
	std::string _frontFaceWinding = "ccw";
	bool _wireframe = false;

	DORA_TYPE_OVERRIDE(LoveNode);
};

NS_DORA_END
