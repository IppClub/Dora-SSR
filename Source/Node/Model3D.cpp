/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"

#include "Node/Model3D.h"

#include "Cache/Model3DCache.h"
#include "Cache/TextureCache.h"

#ifndef DORA_NO_RUST
extern "C" {
void dora_3d_model_set_update_when_visible(uint64_t instance, bool whenVisible);
bool dora_3d_model_get_update_when_visible(uint64_t instance);
float dora_3d_model_play_layer(uint64_t instance, uint32_t layer, const char* name, int32_t loop, float blendTime);
void dora_3d_model_stop_layer(uint64_t instance, uint32_t layer, float blendTime);
void dora_3d_model_set_layer_weight(uint64_t instance, uint32_t layer, float weight);
void dora_3d_model_set_layer_additive(uint64_t instance, uint32_t layer, int32_t additive);
int32_t dora_3d_model_set_layer_mask(uint64_t instance, uint32_t layer, const char* boneName, int32_t includeChildren);
float dora_3d_model_play_one_shot(uint64_t instance, const char* name, float weight, float fadeIn, float fadeOut, const char* maskBone);
void dora_3d_model_stop_one_shot(uint64_t instance, float fadeOut);
void dora_3d_model_clear_blend_space_1d(uint64_t instance);
int32_t dora_3d_model_add_blend_space_1d_point(uint64_t instance, const char* clipName, float position);
void dora_3d_model_set_blend_space_1d_position(uint64_t instance, float position);
void dora_3d_model_get_bone_world_position(uint64_t instance, const char* name, float* output);
void dora_3d_model_get_bone_world_angles(uint64_t instance, const char* name, float* output);
float dora_3d_model_get_morph_weight(uint64_t instance, const char* name);
int32_t dora_3d_model_set_morph_weight(uint64_t instance, const char* name, float weight);
void dora_3d_model_clear_morph_weights(uint64_t instance);
int32_t dora_3d_model_set_root_motion_bone(uint64_t instance, const char* boneName, int32_t lockXZ, int32_t lockY, int32_t lockRotation);
void dora_3d_model_get_root_motion_delta_position(uint64_t instance, float* output);
void dora_3d_model_get_root_motion_delta_angles(uint64_t instance, float* output);
int32_t dora_3d_model_set_look_at(uint64_t instance, const char* boneName, float targetWorldPosX, float targetWorldPosY, float targetWorldPosZ, float weight, float maxAngleDeg, float forwardAxisX, float forwardAxisY, float forwardAxisZ);
void dora_3d_model_clear_look_at(uint64_t instance, const char* boneName);
int32_t dora_3d_model_set_two_bone_ik(uint64_t instance, const char* endBoneName, float targetWorldPosX, float targetWorldPosY, float targetWorldPosZ, float poleWorldPosX, float poleWorldPosY, float poleWorldPosZ, float weight);
void dora_3d_model_clear_two_bone_ik(uint64_t instance, const char* endBoneName);
int32_t dora_3d_model_add_spring_bone(uint64_t instance, const char* boneName, float stiffness, float damping, float gravityX, float gravityY, float gravityZ, float radius);
int32_t dora_3d_model_add_spring_collider(uint64_t instance, const char* boneName, float offsetX, float offsetY, float offsetZ, float radius);
void dora_3d_model_clear_spring_bones(uint64_t instance);
uint32_t dora_3d_model_instance_load_animations(uint64_t instance, uint64_t source);
int32_t dora_3d_model_needs_update(uint64_t instance);
uint64_t dora_3d_model_instantiate(uint64_t model, uint64_t node);
void dora_3d_model_instance_destroy(uint64_t instance);
uint32_t dora_3d_model_instance_animation_count(uint64_t instance);
uint32_t dora_3d_model_instance_animation_name(uint64_t instance, uint32_t index, char* output, uint32_t capacity);
int32_t dora_3d_model_instance_has_node(uint64_t instance, const char* name);
int32_t dora_3d_model_instance_attach_to_node(uint64_t instance, const char* name, uint64_t child);
int32_t dora_3d_model_instance_bounds(uint64_t instance, int32_t worldSpace, float* min, float* max);
uint32_t dora_3d_model_instance_material_count(uint64_t instance);
int32_t dora_3d_model_instance_material_get_base_color(uint64_t instance, uint32_t index, float* output);
int32_t dora_3d_model_instance_material_set_base_color(uint64_t instance, uint32_t index, float r, float g, float b, float a);
int32_t dora_3d_model_instance_material_get_emissive(uint64_t instance, uint32_t index, float* output);
int32_t dora_3d_model_instance_material_set_emissive(uint64_t instance, uint32_t index, float r, float g, float b);
float dora_3d_model_instance_material_get_emissive_intensity(uint64_t instance, uint32_t index);
int32_t dora_3d_model_instance_material_set_emissive_intensity(uint64_t instance, uint32_t index, float intensity);
int32_t dora_3d_model_instance_material_get_pbr(uint64_t instance, uint32_t index, float* metallic, float* roughness);
int32_t dora_3d_model_instance_material_set_pbr(uint64_t instance, uint32_t index, float metallic, float roughness);
int32_t dora_3d_model_instance_material_get_alpha(uint64_t instance, uint32_t index, float* alphaCutoff);
int32_t dora_3d_model_instance_material_set_alpha(uint64_t instance, uint32_t index, uint8_t alphaMode, float alphaCutoff);
int32_t dora_3d_model_instance_material_set_texture(uint64_t instance, uint32_t index, uint8_t slot, uint16_t bgfxTexture);
float dora_3d_model_play(uint64_t instance, const char* name, int32_t loop, float blendTime);
void dora_3d_model_stop(uint64_t instance, int32_t resetPose);
int32_t dora_3d_model_is_playing(uint64_t instance);
void dora_3d_model_set_elapsed(uint64_t instance, float time);
float dora_3d_model_get_recovery(uint64_t instance);
void dora_3d_model_set_recovery(uint64_t instance, float seconds);
uint32_t dora_3d_model_get_clip_name(uint64_t instance, int32_t lastCompleted, char* output, uint32_t capacity);
float dora_3d_model_get_animation_duration(uint64_t instance, const char* name);
int32_t dora_3d_model_queue(uint64_t instance, const char* name, int32_t looping, float blendTime);
int32_t dora_3d_model_add_animation_event(uint64_t instance, const char* clip, float time, const char* event);
void dora_3d_model_clear_animation_events(uint64_t instance, const char* clip);
void dora_3d_model_drain_events(uint64_t instance, void* context,
	void (*sink)(void*, uint8_t, const char*, size_t, const char*, size_t));
void dora_3d_model_pause(uint64_t instance);
void dora_3d_model_resume(uint64_t instance);
int32_t dora_3d_model_is_paused(uint64_t instance);
void dora_3d_model_set_speed(uint64_t instance, float speed);
float dora_3d_model_get_speed(uint64_t instance);
float dora_3d_model_get_elapsed(uint64_t instance);
float dora_3d_model_get_duration(uint64_t instance);
int32_t dora_3d_model_update(uint64_t instance, float delta_time);
float dora_3d_model_instance_ray_cast(uint64_t instance, float origin_x, float origin_y, float origin_z, float direction_x, float direction_y, float direction_z);
}
#endif // DORA_NO_RUST

NS_DORA_BEGIN

Material3D::Material3D(NotNull<Model3D, 1> model, uint32_t index)
	: _model(model)
	, _index(index) { }

void Material3D::setBaseColor(Color color) {
#ifndef DORA_NO_RUST
	if (_model && _model->_instance != 0) {
		auto value = color.toVec4();
		dora_3d_model_instance_material_set_base_color(
			_model->_instance, _index, value.x, value.y, value.z, value.w);
	}
#endif // DORA_NO_RUST
}

Color Material3D::getBaseColor() const noexcept {
#ifdef DORA_NO_RUST
	return Color::White;
#else
	Vec4 value{1.0f, 1.0f, 1.0f, 1.0f};
	if (_model && _model->_instance != 0) {
		dora_3d_model_instance_material_get_base_color(_model->_instance, _index, &value.x);
	}
	return Color(value);
#endif // DORA_NO_RUST
}

void Material3D::setEmissive(Color3 color) {
#ifndef DORA_NO_RUST
	if (_model && _model->_instance != 0) {
		auto value = color.toVec3();
		dora_3d_model_instance_material_set_emissive(
			_model->_instance, _index, value.x, value.y, value.z);
	}
#endif // DORA_NO_RUST
}

Color3 Material3D::getEmissive() const noexcept {
#ifdef DORA_NO_RUST
	return Color3{};
#else
	Vec3 value;
	if (_model && _model->_instance != 0) {
		dora_3d_model_instance_material_get_emissive(_model->_instance, _index, &value.x);
	}
	return Color3(value);
#endif // DORA_NO_RUST
}

void Material3D::setEmissiveIntensity(float intensity) {
#ifndef DORA_NO_RUST
	if (_model && _model->_instance != 0) {
		dora_3d_model_instance_material_set_emissive_intensity(_model->_instance, _index, intensity);
	}
#endif
}

float Material3D::getEmissiveIntensity() const noexcept {
#ifndef DORA_NO_RUST
	if (_model && _model->_instance != 0) {
		return dora_3d_model_instance_material_get_emissive_intensity(_model->_instance, _index);
	}
#endif
	return 1.0f;
}

void Material3D::setMetallic(float metallic) {
#ifndef DORA_NO_RUST
	if (_model && _model->_instance != 0) {
		float currentMetallic = 0.0f;
		float roughness = 1.0f;
		dora_3d_model_instance_material_get_pbr(
			_model->_instance, _index, &currentMetallic, &roughness);
		dora_3d_model_instance_material_set_pbr(
			_model->_instance, _index, metallic, roughness);
	}
#endif // DORA_NO_RUST
}

float Material3D::getMetallic() const noexcept {
#ifdef DORA_NO_RUST
	return 0.0f;
#else
	float metallic = 0.0f;
	float roughness = 1.0f;
	if (_model && _model->_instance != 0) {
		dora_3d_model_instance_material_get_pbr(
			_model->_instance, _index, &metallic, &roughness);
	}
	return metallic;
#endif // DORA_NO_RUST
}

void Material3D::setRoughness(float roughness) {
#ifndef DORA_NO_RUST
	if (_model && _model->_instance != 0) {
		float metallic = 0.0f;
		float currentRoughness = 1.0f;
		dora_3d_model_instance_material_get_pbr(
			_model->_instance, _index, &metallic, &currentRoughness);
		dora_3d_model_instance_material_set_pbr(
			_model->_instance, _index, metallic, roughness);
	}
#endif // DORA_NO_RUST
}

float Material3D::getRoughness() const noexcept {
#ifdef DORA_NO_RUST
	return 1.0f;
#else
	float metallic = 0.0f;
	float roughness = 1.0f;
	if (_model && _model->_instance != 0) {
		dora_3d_model_instance_material_get_pbr(
			_model->_instance, _index, &metallic, &roughness);
	}
	return roughness;
#endif // DORA_NO_RUST
}

void Material3D::setAlphaMode(MaterialAlphaMode3D mode) {
#ifndef DORA_NO_RUST
	if (_model && _model->_instance != 0) {
		float alphaCutoff = 0.5f;
		dora_3d_model_instance_material_get_alpha(_model->_instance, _index, &alphaCutoff);
		dora_3d_model_instance_material_set_alpha(
			_model->_instance, _index, s_cast<uint8_t>(mode), alphaCutoff);
	}
#endif // DORA_NO_RUST
}

MaterialAlphaMode3D Material3D::getAlphaMode() const noexcept {
#ifdef DORA_NO_RUST
	return MaterialAlphaMode3D::Opaque;
#else
	float alphaCutoff = 0.5f;
	if (_model && _model->_instance != 0) {
		auto mode = dora_3d_model_instance_material_get_alpha(
			_model->_instance, _index, &alphaCutoff);
		if (mode >= 0 && mode <= 2) return s_cast<MaterialAlphaMode3D>(mode);
	}
	return MaterialAlphaMode3D::Opaque;
#endif // DORA_NO_RUST
}

void Material3D::setAlphaModeValue(uint8_t mode) {
	AssertIf(mode > s_cast<uint8_t>(MaterialAlphaMode3D::Blend),
		"Invalid MaterialAlphaMode3D value {}.", mode);
	setAlphaMode(s_cast<MaterialAlphaMode3D>(mode));
}

uint8_t Material3D::getAlphaModeValue() const noexcept {
	return s_cast<uint8_t>(getAlphaMode());
}

void Material3D::setAlphaCutoff(float alphaCutoff) {
#ifndef DORA_NO_RUST
	if (_model && _model->_instance != 0) {
		float currentAlphaCutoff = 0.5f;
		auto mode = dora_3d_model_instance_material_get_alpha(
			_model->_instance, _index, &currentAlphaCutoff);
		if (mode >= 0) {
			dora_3d_model_instance_material_set_alpha(
				_model->_instance, _index, s_cast<uint8_t>(mode), alphaCutoff);
		}
	}
#endif // DORA_NO_RUST
}

float Material3D::getAlphaCutoff() const noexcept {
#ifdef DORA_NO_RUST
	return 0.5f;
#else
	float alphaCutoff = 0.5f;
	if (_model && _model->_instance != 0) {
		dora_3d_model_instance_material_get_alpha(_model->_instance, _index, &alphaCutoff);
	}
	return alphaCutoff;
#endif // DORA_NO_RUST
}

void Material3D::setTexture(uint8_t slot, Texture2D* texture) {
	if (slot >= _textures.size()) return;
	_textures[slot] = texture;
#ifndef DORA_NO_RUST
	if (_model && _model->_instance != 0) {
		auto handle = texture ? texture->getHandle().idx : UINT16_MAX;
		dora_3d_model_instance_material_set_texture(_model->_instance, _index, slot, handle);
	}
#endif // DORA_NO_RUST
}

void Material3D::setBaseColorTexture(Texture2D* texture) {
	setTexture(0, texture);
}

void Material3D::clearBaseColorTexture() {
	setTexture(0, nullptr);
}

void Material3D::setMetallicRoughnessTexture(Texture2D* texture) {
	setTexture(1, texture);
}

void Material3D::clearMetallicRoughnessTexture() {
	setTexture(1, nullptr);
}

void Material3D::setNormalTexture(Texture2D* texture) {
	setTexture(2, texture);
}

void Material3D::clearNormalTexture() {
	setTexture(2, nullptr);
}

void Material3D::setEmissiveTexture(Texture2D* texture) {
	setTexture(3, texture);
}

void Material3D::clearEmissiveTexture() {
	setTexture(3, nullptr);
}

void Material3D::setOcclusionTexture(Texture2D* texture) {
	setTexture(4, texture);
}

void Material3D::clearOcclusionTexture() {
	setTexture(4, nullptr);
}

void Material3D::clearModel() {
	_model = nullptr;
	for (auto& texture : _textures) texture = nullptr;
}

void Material3D::cleanup() {
	clearModel();
	Object::cleanup();
}

Model3D::Model3D()
	: _instance(0)
	, _playing(false)
	, _paused(false) { }

Model3D::Model3D(String path)
	: _filename(path.toString())
	, _instance(0)
	, _playing(false)
	, _paused(false) { }

Model3D::~Model3D() {
	stop();
	removeAllChildren(false);
	destroyInstance();
}

void Model3D::destroyInstance() {
#ifndef DORA_NO_RUST
	if (_instance != 0) {
		for (auto& material : _materials) {
			if (material) material->clearModel();
		}
		_materials.clear();
		dora_3d_model_instance_destroy(_instance);
		_instance = 0;
	}
#endif // DORA_NO_RUST
}

float Model3D::rayCast(const Vec3& origin, const Vec3& direction) const {
#ifdef DORA_NO_RUST
	return -1.0f;
#else
	if (_instance == 0) return -1.0f;
	return dora_3d_model_instance_ray_cast(
		_instance,
		origin.x,
		origin.y,
		origin.z,
		direction.x,
		direction.y,
		direction.z);
#endif // DORA_NO_RUST
}

bool Model3D::init() {
	if (!Node3D::init()) return false;
#ifdef DORA_NO_RUST
	setAsManaged();
	return false;
#else
	_modelDef = SharedModel3DCache.load(_filename);
	if (!_modelDef) {
		setAsManaged();
		return false;
	}
	_instance = dora_3d_model_instantiate(_modelDef->getHandle(), getHandle());
	if (_instance == 0) {
		setAsManaged();
		return false;
	}
	return true;
#endif // DORA_NO_RUST
}

bool Model3D::isPlaying() const noexcept {
	return _playing;
}

bool Model3D::isPaused() const noexcept {
	return _paused;
}

uint32_t Model3D::getAnimationCount() const noexcept {
#ifdef DORA_NO_RUST
	return 0;
#else
	return _instance != 0 ? dora_3d_model_instance_animation_count(_instance) : 0;
#endif // DORA_NO_RUST
}

uint32_t Model3D::getMaterialCount() const noexcept {
#ifdef DORA_NO_RUST
	return 0;
#else
	return _instance != 0 ? dora_3d_model_instance_material_count(_instance) : 0;
#endif // DORA_NO_RUST
}

Material3D* Model3D::getMaterial(uint32_t index) {
	if (_instance == 0 || index >= getMaterialCount()) return nullptr;
	if (_materials.size() <= index) _materials.resize(index + 1);
	if (!_materials[index]) {
		_materials[index] = Object::create<Material3D>(this, index);
	}
	return _materials[index].get();
}

std::string Model3D::getAnimationName(uint32_t index) const {
#ifdef DORA_NO_RUST
	return {};
#else
	if (_instance == 0) return {};
	auto size = dora_3d_model_instance_animation_name(_instance, index, nullptr, 0);
	if (size == 0) return {};
	std::string name(size + 1, '\0');
	dora_3d_model_instance_animation_name(_instance, index, name.data(), size + 1);
	name.resize(size);
	return name;
#endif // DORA_NO_RUST
}

bool Model3D::hasNode(String name) const {
#ifdef DORA_NO_RUST
	return false;
#else
	if (_instance == 0) return false;
	auto value = name.toString();
	return dora_3d_model_instance_has_node(_instance, value.c_str()) != 0;
#endif // DORA_NO_RUST
}

bool Model3D::attachToNode(String name, NotNull<Node3D, 2> child) {
#ifdef DORA_NO_RUST
	return false;
#else
	if (_instance == 0 || child.get() == this || child->getHandle() == 0) return false;
	for (auto ancestor = getParent(); ancestor; ancestor = ancestor->getParent()) {
		if (ancestor == child.get()) return false;
	}
	auto value = name.toString();
	// Rust validates the bone and reparents atomically. Leave the old C++
	// parent alone if attachment fails, and preserve the new Rust parent on success.
	if (dora_3d_model_instance_attach_to_node(_instance, value.c_str(), child->getHandle()) == 0) return false;
	adoptAttachedChild(child.get());
	return true;
#endif // DORA_NO_RUST
}

bool Model3D::getBounds(bool worldSpace, Vec3& min, Vec3& max) const {
#ifdef DORA_NO_RUST
	return false;
#else
	if (_instance == 0) return false;
	return dora_3d_model_instance_bounds(
		_instance, worldSpace ? 1 : 0, &min.x, &max.x) != 0;
#endif // DORA_NO_RUST
}

Vec3 Model3D::getLocalBoundsMin() const {
	Vec3 min;
	Vec3 max;
	return getBounds(false, min, max) ? min : Vec3{};
}

Vec3 Model3D::getLocalBoundsMax() const {
	Vec3 min;
	Vec3 max;
	return getBounds(false, min, max) ? max : Vec3{};
}

Vec3 Model3D::getWorldBoundsMin() const {
	Vec3 min;
	Vec3 max;
	return getBounds(true, min, max) ? min : Vec3{};
}

Vec3 Model3D::getWorldBoundsMax() const {
	Vec3 min;
	Vec3 max;
	return getBounds(true, min, max) ? max : Vec3{};
}

bool Model3D::isUpdateWhenVisible() const noexcept {
#ifndef DORA_NO_RUST
	return _instance != 0 && dora_3d_model_get_update_when_visible(_instance);
#else
	return false;
#endif // DORA_NO_RUST
}

void Model3D::setUpdateWhenVisible(bool value) {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_set_update_when_visible(_instance, value);
#endif // DORA_NO_RUST
}

void Model3D::setSpeed(float speed) {
#ifndef DORA_NO_RUST
	if (_instance != 0) {
		dora_3d_model_set_speed(_instance, speed);
	}
#endif // DORA_NO_RUST
}

float Model3D::getSpeed() const noexcept {
#ifdef DORA_NO_RUST
	return 1.0f;
#else
	return _instance != 0 ? dora_3d_model_get_speed(_instance) : 1.0f;
#endif // DORA_NO_RUST
}

float Model3D::getDuration() const noexcept {
#ifdef DORA_NO_RUST
	return 0.0f;
#else
	return _instance != 0 ? dora_3d_model_get_duration(_instance) : 0.0f;
#endif // DORA_NO_RUST
}

float Model3D::getElapsed() const noexcept {
#ifdef DORA_NO_RUST
	return 0.0f;
#else
	return _instance != 0 ? dora_3d_model_get_elapsed(_instance) : 0.0f;
#endif // DORA_NO_RUST
}

void Model3D::setElapsed(float time) {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_set_elapsed(_instance, time);
#endif // DORA_NO_RUST
}

float Model3D::getRecovery() const noexcept {
#ifndef DORA_NO_RUST
	if (_instance != 0) return dora_3d_model_get_recovery(_instance);
#endif // DORA_NO_RUST
	return 0.0f;
}

void Model3D::setRecovery(float seconds) {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_set_recovery(_instance, seconds);
#endif // DORA_NO_RUST
}

std::string Model3D::getClipName(bool lastCompleted) const {
#ifndef DORA_NO_RUST
	if (_instance != 0) {
		auto size = dora_3d_model_get_clip_name(_instance, lastCompleted, nullptr, 0);
		if (size != 0) {
			std::string name(size + 1, '\0');
			dora_3d_model_get_clip_name(_instance, lastCompleted, name.data(), size + 1);
			name.resize(size);
			return name;
		}
	}
#endif // DORA_NO_RUST
	return {};
}

std::string Model3D::getCurrent() const {
	return getClipName(false);
}

std::string Model3D::getLastCompleted() const {
	return getClipName(true);
}

float Model3D::getAnimationDuration(String name) const {
#ifndef DORA_NO_RUST
	if (_instance != 0) return dora_3d_model_get_animation_duration(_instance, name.toString().c_str());
#endif // DORA_NO_RUST
	return 0.0f;
}

bool Model3D::addAnimationEvent(String clipName, float time, String eventName) {
#ifndef DORA_NO_RUST
	if (_instance != 0) {
		return dora_3d_model_add_animation_event(_instance, clipName.toString().c_str(), time, eventName.toString().c_str()) != 0;
	}
#endif // DORA_NO_RUST
	return false;
}

void Model3D::clearAnimationEvents(String clipName) {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_clear_animation_events(_instance, clipName.toString().c_str());
#endif // DORA_NO_RUST
}

void Model3D::onAnimationEnd(const std::function<void(String)>& handler) {
	_animationEnd = handler;
}

void Model3D::onAnimationLoop(const std::function<void(String)>& handler) {
	_animationLoop = handler;
}

void Model3D::onAnimationEvent(const std::function<void(String, String)>& handler) {
	_animationEvent = handler;
}

float Model3D::play(String name, bool loop, float blendTime) {
#ifdef DORA_NO_RUST
	return 0.0f;
#else
	if (_instance == 0) return 0.0f;
	float duration = dora_3d_model_play(_instance, name.toString().c_str(), loop, blendTime);
	if (duration < 0.0f) return 0.0f;
	scheduleAnimationUpdate();
	return duration;
#endif // DORA_NO_RUST
}

void Model3D::scheduleAnimationUpdate() {
#ifndef DORA_NO_RUST
	if (_instance == 0) return;
	_playing = dora_3d_model_is_playing(_instance) != 0;
	_paused = dora_3d_model_is_paused(_instance) != 0;
	auto item = getScheduledItem();
	if (!item->iter) getScheduler()->schedule(item);
#endif // DORA_NO_RUST
}

void Model3D::stop(bool resetPose) {
#ifndef DORA_NO_RUST
	if (_instance != 0) {
		dora_3d_model_stop(_instance, resetPose);
		if (dora_3d_model_needs_update(_instance) != 0) {
			scheduleAnimationUpdate();
			return;
		}
	}
#endif // DORA_NO_RUST
	if (_scheduledItem && _scheduledItem->iter) {
		getScheduler()->unschedule(_scheduledItem.get());
	}
	_playing = false;
	_paused = false;
}

uint32_t Model3D::loadAnimations(String path) {
#ifndef DORA_NO_RUST
	if (_instance != 0) {
		auto def = SharedModel3DCache.load(path);
		if (def) {
			const auto count = dora_3d_model_instance_load_animations(_instance, def->getHandle());
			if (count != 0 && std::none_of(_animationDefs.begin(), _animationDefs.end(),
				[&](const auto& retained) { return retained.get() == def; })) {
				_animationDefs.emplace_back(def);
			}
			return count;
		}
	}
#endif // DORA_NO_RUST
	return 0;
}

float Model3D::playLayer(uint32_t layer, String name, bool loop, float blendTime) {
#ifndef DORA_NO_RUST
	if (_instance == 0) return 0.0f;
	const auto result = dora_3d_model_play_layer(_instance, layer, name.toString().c_str(), loop, blendTime);
	if (result >= 0.0f) scheduleAnimationUpdate();
	return std::max(result, 0.0f);
#else
	return 0.0f;
#endif // DORA_NO_RUST
}

void Model3D::stopLayer(uint32_t layer, float blendTime) {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_stop_layer(_instance, layer, blendTime);
#endif // DORA_NO_RUST
}

void Model3D::setLayerWeight(uint32_t layer, float weight) {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_set_layer_weight(_instance, layer, weight);
#endif // DORA_NO_RUST
}

void Model3D::setLayerAdditive(uint32_t layer, bool additive) {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_set_layer_additive(_instance, layer, additive);
#endif // DORA_NO_RUST
}

bool Model3D::setLayerMask(uint32_t layer, String boneName, bool includeChildren) {
#ifndef DORA_NO_RUST
	if (_instance != 0) return dora_3d_model_set_layer_mask(_instance, layer, boneName.toString().c_str(), includeChildren) != 0;
#endif // DORA_NO_RUST
	return false;
}

float Model3D::playOneShot(String name, float weight, float fadeIn, float fadeOut, String maskBone) {
#ifndef DORA_NO_RUST
	if (_instance == 0) return 0.0f;
	const auto result = dora_3d_model_play_one_shot(_instance, name.toString().c_str(), weight, fadeIn, fadeOut, maskBone.toString().c_str());
	if (result >= 0.0f) scheduleAnimationUpdate();
	return std::max(result, 0.0f);
#else
	return 0.0f;
#endif // DORA_NO_RUST
}

void Model3D::stopOneShot(float fadeOut) {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_stop_one_shot(_instance, fadeOut);
#endif // DORA_NO_RUST
}

void Model3D::clearBlendSpace1D() {
#ifndef DORA_NO_RUST
	if (_instance != 0) {
		dora_3d_model_clear_blend_space_1d(_instance);
		_playing = dora_3d_model_is_playing(_instance) != 0;
		_paused = dora_3d_model_is_paused(_instance) != 0;
	}
#endif // DORA_NO_RUST
}

bool Model3D::addBlendSpace1DPoint(String clipName, float position) {
#ifndef DORA_NO_RUST
	if (_instance == 0) return false;
	const auto result = dora_3d_model_add_blend_space_1d_point(_instance, clipName.toString().c_str(), position);
	if (result != 0) scheduleAnimationUpdate();
	return result != 0;
#else
	return false;
#endif // DORA_NO_RUST
}

void Model3D::setBlendSpace1DPosition(float position) {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_set_blend_space_1d_position(_instance, position);
#endif // DORA_NO_RUST
}

Vec3 Model3D::getBoneWorldPosition(String name) const {
#ifndef DORA_NO_RUST
	float data[3] = {};
	if (_instance != 0) dora_3d_model_get_bone_world_position(_instance, name.toString().c_str(), data);
	return {data[0], data[1], data[2]};
#else
	return {};
#endif // DORA_NO_RUST
}

Vec3 Model3D::getBoneWorldAngles(String name) const {
#ifndef DORA_NO_RUST
	float data[3] = {};
	if (_instance != 0) dora_3d_model_get_bone_world_angles(_instance, name.toString().c_str(), data);
	return {data[0], data[1], data[2]};
#else
	return {};
#endif // DORA_NO_RUST
}

float Model3D::getMorphWeight(String name) const {
#ifndef DORA_NO_RUST
	if (_instance != 0) return dora_3d_model_get_morph_weight(_instance, name.toString().c_str());
#endif // DORA_NO_RUST
	return 0.0f;
}

bool Model3D::setMorphWeight(String name, float weight) {
#ifndef DORA_NO_RUST
	if (_instance != 0) return dora_3d_model_set_morph_weight(_instance, name.toString().c_str(), weight) != 0;
#endif // DORA_NO_RUST
	return false;
}

void Model3D::clearMorphWeights() {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_clear_morph_weights(_instance);
#endif // DORA_NO_RUST
}

bool Model3D::setRootMotionBone(String boneName, bool lockXZ, bool lockY, bool lockRotation) {
#ifndef DORA_NO_RUST
	if (_instance != 0) return dora_3d_model_set_root_motion_bone(_instance, boneName.toString().c_str(), lockXZ, lockY, lockRotation) != 0;
#endif // DORA_NO_RUST
	return false;
}

Vec3 Model3D::getRootMotionDeltaPosition() const {
#ifndef DORA_NO_RUST
	float data[3] = {};
	if (_instance != 0) dora_3d_model_get_root_motion_delta_position(_instance, data);
	return {data[0], data[1], data[2]};
#else
	return {};
#endif // DORA_NO_RUST
}

Vec3 Model3D::getRootMotionDeltaAngles() const {
#ifndef DORA_NO_RUST
	float data[3] = {};
	if (_instance != 0) dora_3d_model_get_root_motion_delta_angles(_instance, data);
	return {data[0], data[1], data[2]};
#else
	return {};
#endif // DORA_NO_RUST
}

bool Model3D::setLookAt(String boneName, const Vec3& targetWorldPos, float weight, float maxAngleDeg, const Vec3& forwardAxis) {
#ifndef DORA_NO_RUST
	if (_instance != 0 && dora_3d_model_set_look_at(_instance, boneName.toString().c_str(),
		targetWorldPos.x, targetWorldPos.y, targetWorldPos.z, weight, maxAngleDeg,
		forwardAxis.x, forwardAxis.y, forwardAxis.z) != 0) {
		scheduleAnimationUpdate();
		return true;
	}
#endif // DORA_NO_RUST
	return false;
}

void Model3D::clearLookAt(String boneName) {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_clear_look_at(_instance, boneName.toString().c_str());
#endif // DORA_NO_RUST
}

bool Model3D::setTwoBoneIK(String endBoneName, const Vec3& targetWorldPos, const Vec3& poleWorldPos, float weight) {
#ifndef DORA_NO_RUST
	if (_instance != 0 && dora_3d_model_set_two_bone_ik(_instance, endBoneName.toString().c_str(),
		targetWorldPos.x, targetWorldPos.y, targetWorldPos.z,
		poleWorldPos.x, poleWorldPos.y, poleWorldPos.z, weight) != 0) {
		scheduleAnimationUpdate();
		return true;
	}
#endif // DORA_NO_RUST
	return false;
}

void Model3D::clearTwoBoneIK(String endBoneName) {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_clear_two_bone_ik(_instance, endBoneName.toString().c_str());
#endif // DORA_NO_RUST
}

bool Model3D::addSpringBone(String boneName, float stiffness, float damping, const Vec3& gravity, float radius) {
#ifndef DORA_NO_RUST
	if (_instance == 0) return false;
	const auto result = dora_3d_model_add_spring_bone(_instance, boneName.toString().c_str(), stiffness, damping, gravity.x, gravity.y, gravity.z, radius);
	if (result != 0) scheduleAnimationUpdate();
	return result != 0;
#else
	return false;
#endif // DORA_NO_RUST
}

bool Model3D::addSpringCollider(String boneName, const Vec3& offset, float radius) {
#ifndef DORA_NO_RUST
	if (_instance != 0) return dora_3d_model_add_spring_collider(_instance, boneName.toString().c_str(), offset.x, offset.y, offset.z, radius) != 0;
#endif // DORA_NO_RUST
	return false;
}

void Model3D::clearSpringBones() {
#ifndef DORA_NO_RUST
	if (_instance != 0) dora_3d_model_clear_spring_bones(_instance);
#endif // DORA_NO_RUST
}

void Model3D::pause() {
#ifndef DORA_NO_RUST
	if (_instance != 0 && _playing && !_paused) {
		dora_3d_model_pause(_instance);
		_paused = dora_3d_model_is_paused(_instance) != 0;
	}
#endif // DORA_NO_RUST
}

void Model3D::resume() {
#ifndef DORA_NO_RUST
	if (_instance != 0 && _playing && _paused) {
		dora_3d_model_resume(_instance);
		_paused = false;
	}
#endif // DORA_NO_RUST
}

void Model3D::cleanup() {
	Ref<Model3D> self(this);
	_animationEnd = nullptr;
	_animationLoop = nullptr;
	_animationEvent = nullptr;
	stop();
	removeAllChildren(true);
	destroyInstance();
	_animationDefs.clear();
	_modelDef = nullptr;
	Node3D::cleanup();
}

bool Model3D::update(double deltaTime) {
#ifndef DORA_NO_RUST
	if (_instance != 0) {
		Ref<Model3D> self(this);
		const auto instance = _instance;
		const bool needsUpdate = dora_3d_model_update(instance, s_cast<float>(deltaTime)) != 0;
		_playing = dora_3d_model_is_playing(instance) != 0;
		_paused = dora_3d_model_is_paused(instance) != 0;
		struct Event {
			uint8_t kind;
			std::string clip;
			std::string marker;
		};
		std::vector<Event> events;
		dora_3d_model_drain_events(instance, &events,
			[](void* context, uint8_t kind, const char* clip, size_t clipSize, const char* marker, size_t markerSize) {
				s_cast<std::vector<Event>*>(context)->push_back(
					{kind, std::string(clip, clipSize), std::string(marker, markerSize)});
			});
		// Invoke user code only after Rust drains the batch and releases its locks.
		for (const auto& event : events) {
			if (_instance != instance) break;
			switch (event.kind) {
				case 0:
					if (auto handler = _animationEnd) handler(event.clip);
					break;
				case 1:
					if (auto handler = _animationLoop) handler(event.clip);
					break;
				case 2:
					if (auto handler = _animationEvent) handler(event.clip, event.marker);
					break;
			}
		}
		return _instance == 0 || (!needsUpdate && dora_3d_model_needs_update(instance) == 0);
	}
#endif // DORA_NO_RUST
	return true;
}

NS_DORA_END
