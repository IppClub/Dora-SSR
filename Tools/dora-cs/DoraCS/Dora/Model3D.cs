/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */


using System.Runtime.InteropServices;
using int64_t = long;
using int32_t = int;

namespace Dora
{
	internal static partial class Native
	{
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_type();
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_set_update_when_visible(int64_t self, int32_t val);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_is_update_when_visible(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_set_speed(int64_t self, float val);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern float model3d_get_speed(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern float model3d_get_duration(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_set_elapsed(int64_t self, float val);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern float model3d_get_elapsed(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_set_recovery(int64_t self, float val);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern float model3d_get_recovery(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_get_current(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_get_last_completed(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_is_playing(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_is_paused(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_get_animation_count(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_get_material_count(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_get_animation_name(int64_t self, int32_t index);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern float model3d_get_animation_duration(int64_t self, int64_t name);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_has_node(int64_t self, int64_t name);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_attach_to_node(int64_t self, int64_t name, int64_t child);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_get_local_bounds_min(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_get_local_bounds_max(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_get_world_bounds_min(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_get_world_bounds_max(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_get_material(int64_t self, int32_t index);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern float model3d_play(int64_t self, int64_t name, int32_t looped, float blendTime);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_stop(int64_t self, int32_t resetPose);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_pause(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_resume(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_add_animation_event(int64_t self, int64_t clipName, float time, int64_t eventName);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_clear_animation_events(int64_t self, int64_t clipName);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_on_animation_end(int64_t self, int32_t func0, int64_t stack0);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_on_animation_loop(int64_t self, int32_t func0, int64_t stack0);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_on_animation_event(int64_t self, int32_t func0, int64_t stack0);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_load_animations(int64_t self, int64_t path);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern float model3d_play_layer(int64_t self, int32_t layer, int64_t name, int32_t looped, float blendTime);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_stop_layer(int64_t self, int32_t layer, float blendTime);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_set_layer_weight(int64_t self, int32_t layer, float weight);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_set_layer_additive(int64_t self, int32_t layer, int32_t additive);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_set_layer_mask(int64_t self, int32_t layer, int64_t boneName, int32_t includeChildren);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern float model3d_play_one_shot(int64_t self, int64_t name, float weight, float fadeIn, float fadeOut, int64_t maskBone);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_stop_one_shot(int64_t self, float fadeOut);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_clear_blend_space1_d(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_add_blend_space1_d_point(int64_t self, int64_t clipName, float position);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_set_blend_space1_d_position(int64_t self, float position);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_get_bone_world_position(int64_t self, int64_t name);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_get_bone_world_angles(int64_t self, int64_t name);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern float model3d_get_morph_weight(int64_t self, int64_t name);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_set_morph_weight(int64_t self, int64_t name, float weight);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_clear_morph_weights(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_set_root_motion_bone(int64_t self, int64_t boneName, int32_t lockXZ, int32_t lockY, int32_t lockRotation);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_get_root_motion_delta_position(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_get_root_motion_delta_angles(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_set_look_at(int64_t self, int64_t boneName, int64_t targetWorldPos, float weight, float maxAngleDeg, int64_t forwardAxis);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_clear_look_at(int64_t self, int64_t boneName);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_set_two_bone_i_k(int64_t self, int64_t endBoneName, int64_t targetWorldPos, int64_t poleWorldPos, float weight);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_clear_two_bone_i_k(int64_t self, int64_t endBoneName);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_add_spring_bone(int64_t self, int64_t boneName, float stiffness, float damping, int64_t gravity, float radius);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t model3d_add_spring_collider(int64_t self, int64_t boneName, int64_t offset, float radius);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void model3d_clear_spring_bones(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t model3d_new(int64_t path);
	}
} // namespace Dora

namespace Dora
{
	/// <summary>
	/// A 3D model node loaded from a glTF/GLB file.
	/// </summary>
	public partial class Model3D : Node3D
	{
		public static new (int typeId, CreateFunc func) GetTypeInfo()
		{
			return (Native.model3d_type(), From);
		}
		protected Model3D(long raw) : base(raw) { }
		internal static new Model3D From(long raw)
		{
			return new Model3D(raw);
		}
		internal static new Model3D? FromOpt(long raw)
		{
			return raw == 0 ? null : new Model3D(raw);
		}
		/// <summary>Skips automatic pose and mesh updates when not visible, without stopping playback or events. Default false.</summary>
		public bool IsUpdateWhenVisible
		{
			set => Native.model3d_set_update_when_visible(Raw, value ? 1 : 0);
			get => Native.model3d_is_update_when_visible(Raw) != 0;
		}
		/// <summary>Playback speed multiplier.</summary>
		public float Speed
		{
			set => Native.model3d_set_speed(Raw, value);
			get => Native.model3d_get_speed(Raw);
		}
		/// <summary>Duration of the current clip in seconds.</summary>
		public float Duration
		{
			get => Native.model3d_get_duration(Raw);
		}
		/// <summary>Playback time in seconds. Assigning a value seeks to that time.</summary>
		public float Elapsed
		{
			set => Native.model3d_set_elapsed(Raw, value);
			get => Native.model3d_get_elapsed(Raw);
		}
		/// <summary>Default transition duration in seconds.</summary>
		public float Recovery
		{
			set => Native.model3d_set_recovery(Raw, value);
			get => Native.model3d_get_recovery(Raw);
		}
		/// <summary>Name of the current animation, or an empty string.</summary>
		public string Current
		{
			get => Bridge.ToString(Native.model3d_get_current(Raw));
		}
		/// <summary>Name of the last animation to finish, or an empty string.</summary>
		public string LastCompleted
		{
			get => Bridge.ToString(Native.model3d_get_last_completed(Raw));
		}
		/// <summary>Whether an animation is playing.</summary>
		public bool IsPlaying
		{
			get => Native.model3d_is_playing(Raw) != 0;
		}
		/// <summary>Whether animation playback is paused.</summary>
		public bool IsPaused
		{
			get => Native.model3d_is_paused(Raw) != 0;
		}
		/// <summary>Number of animation clips.</summary>
		public int AnimationCount
		{
			get => Native.model3d_get_animation_count(Raw);
		}
		/// <summary>Number of per-instance material slots.</summary>
		public int MaterialCount
		{
			get => Native.model3d_get_material_count(Raw);
		}
		/// <summary>Gets a clip name by zero-based index, or an empty string.</summary>
		public string GetAnimationName(int index)
		{
			return Bridge.ToString(Native.model3d_get_animation_name(Raw, index));
		}
		/// <summary>Gets the named clip duration in seconds, or zero if missing.</summary>
		public float GetAnimationDuration(string name)
		{
			return Native.model3d_get_animation_duration(Raw, Bridge.FromString(name));
		}
		/// <summary>Checks whether an imported glTF node exists.</summary>
		public bool HasNode(string name)
		{
			return Native.model3d_has_node(Raw, Bridge.FromString(name)) != 0;
		}
		/// <summary>Attaches a user-owned Node3D below an imported node.</summary>
		public bool AttachToNode(string name, Node3D child)
		{
			return Native.model3d_attach_to_node(Raw, Bridge.FromString(name), child.Raw) != 0;
		}
		/// <summary>Gets the minimum corner of the model-space bounds.</summary>
		public Vec3 GetLocalBoundsMin()
		{
			return Vec3.From(Native.model3d_get_local_bounds_min(Raw));
		}
		/// <summary>Gets the maximum corner of the model-space bounds.</summary>
		public Vec3 GetLocalBoundsMax()
		{
			return Vec3.From(Native.model3d_get_local_bounds_max(Raw));
		}
		/// <summary>Gets the minimum corner of the world-space bounds.</summary>
		public Vec3 GetWorldBoundsMin()
		{
			return Vec3.From(Native.model3d_get_world_bounds_min(Raw));
		}
		/// <summary>Gets the maximum corner of the world-space bounds.</summary>
		public Vec3 GetWorldBoundsMax()
		{
			return Vec3.From(Native.model3d_get_world_bounds_max(Raw));
		}
		/// <summary>Gets a per-instance material by zero-based index.</summary>
		public Material3D? GetMaterial(int index)
		{
			return Material3D.FromOpt(Native.model3d_get_material(Raw, index));
		}
		/// <summary>Plays a clip by name, or the default clip for an empty name. A negative blend time uses recovery. Returns the duration or zero on failure.</summary>
		public float Play(string name = "", bool looped = false, float blendTime = -1.0f)
		{
			return Native.model3d_play(Raw, Bridge.FromString(name), looped ? 1 : 0, blendTime);
		}
		/// <summary>Stops playback. Pass true to restore the rest pose.</summary>
		public void Stop(bool resetPose = false)
		{
			Native.model3d_stop(Raw, resetPose ? 1 : 0);
		}
		/// <summary>Pauses animation playback.</summary>
		public void Pause()
		{
			Native.model3d_pause(Raw);
		}
		/// <summary>Resumes animation playback.</summary>
		public void Resume()
		{
			Native.model3d_resume(Raw);
		}
		/// <summary>Adds a named marker at a time in seconds within a clip.</summary>
		public bool AddAnimationEvent(string clipName, float time, string eventName)
		{
			return Native.model3d_add_animation_event(Raw, Bridge.FromString(clipName), time, Bridge.FromString(eventName)) != 0;
		}
		/// <summary>Clears all markers on the given clip.</summary>
		public void ClearAnimationEvents(string clipName)
		{
			Native.model3d_clear_animation_events(Raw, Bridge.FromString(clipName));
		}
		/// <summary>Sets the completion callback, which receives the clip name.</summary>
		public void OnAnimationEnd(System.Action<string> handler)
		{
			var stack0 = new CallStack();
			var stack_raw0 = stack0.Raw;
			var func_id0 = Bridge.PushFunction(() =>
			{
				handler(stack0.PopString());
			});
			Native.model3d_on_animation_end(Raw, func_id0, stack_raw0);
		}
		/// <summary>Sets the loop callback, which receives the clip name.</summary>
		public void OnAnimationLoop(System.Action<string> handler)
		{
			var stack0 = new CallStack();
			var stack_raw0 = stack0.Raw;
			var func_id0 = Bridge.PushFunction(() =>
			{
				handler(stack0.PopString());
			});
			Native.model3d_on_animation_loop(Raw, func_id0, stack_raw0);
		}
		/// <summary>Sets the marker callback, which receives the clip name followed by the event name.</summary>
		public void OnAnimationEvent(System.Action<string, string> handler)
		{
			var stack0 = new CallStack();
			var stack_raw0 = stack0.Raw;
			var func_id0 = Bridge.PushFunction(() =>
			{
				handler(stack0.PopString(), stack0.PopString());
			});
			Native.model3d_on_animation_event(Raw, func_id0, stack_raw0);
		}
		/// <summary>Imports compatible clips from another glTF/GLB file and automatically retargets their rest poses.</summary>
		public int LoadAnimations(string path)
		{
			return Native.model3d_load_animations(Raw, Bridge.FromString(path));
		}
		/// <summary>Plays a clip on overlay layer 1–8 and returns its duration in seconds, or zero on failure.</summary>
		public float PlayLayer(int layer, string name, bool looped = false, float blendTime = -1.0f)
		{
			return Native.model3d_play_layer(Raw, layer, Bridge.FromString(name), looped ? 1 : 0, blendTime);
		}
		/// <summary>Stops an overlay layer, optionally fading out over the given time in seconds.</summary>
		public void StopLayer(int layer, float blendTime = 0.0f)
		{
			Native.model3d_stop_layer(Raw, layer, blendTime);
		}
		/// <summary>Sets the blend weight of an overlay layer.</summary>
		public void SetLayerWeight(int layer, float weight)
		{
			Native.model3d_set_layer_weight(Raw, layer, weight);
		}
		/// <summary>Sets whether an overlay layer blends additively.</summary>
		public void SetLayerAdditive(int layer, bool additive)
		{
			Native.model3d_set_layer_additive(Raw, layer, additive ? 1 : 0);
		}
		/// <summary>Restricts an overlay layer to a named bone and optionally its descendants. Pass an empty name to clear the mask.</summary>
		public bool SetLayerMask(int layer, string boneName, bool includeChildren = true)
		{
			return Native.model3d_set_layer_mask(Raw, layer, Bridge.FromString(boneName), includeChildren ? 1 : 0) != 0;
		}
		/// <summary>Plays a one-shot overlay, optionally limited to a bone and its descendants. Fade times are in seconds. Returns the duration, or zero on failure.</summary>
		public float PlayOneShot(string name, float weight = 1.0f, float fadeIn = 0.1f, float fadeOut = 0.15f, string maskBone = "")
		{
			return Native.model3d_play_one_shot(Raw, Bridge.FromString(name), weight, fadeIn, fadeOut, Bridge.FromString(maskBone));
		}
		/// <summary>Stops the one-shot overlay with a fade time in seconds.</summary>
		public void StopOneShot(float fadeOut = 0.1f)
		{
			Native.model3d_stop_one_shot(Raw, fadeOut);
		}
		/// <summary>Clears the base locomotion blend space.</summary>
		public void ClearBlendSpace1D()
		{
			Native.model3d_clear_blend_space1_d(Raw);
		}
		/// <summary>Adds a clip at a point in the base 1D blend space. Samples share a normalized phase.</summary>
		public bool AddBlendSpace1DPoint(string clipName, float position)
		{
			return Native.model3d_add_blend_space1_d_point(Raw, Bridge.FromString(clipName), position) != 0;
		}
		/// <summary>Sets the sample position in the base 1D blend space.</summary>
		public void SetBlendSpace1DPosition(float position)
		{
			Native.model3d_set_blend_space1_d_position(Raw, position);
		}
		/// <summary>Gets the bone position in world space, or zero if missing.</summary>
		public Vec3 GetBoneWorldPosition(string name)
		{
			return Vec3.From(Native.model3d_get_bone_world_position(Raw, Bridge.FromString(name)));
		}
		/// <summary>Gets the bone’s world XYZ Euler angles in degrees, or zero if missing.</summary>
		public Vec3 GetBoneWorldAngles(string name)
		{
			return Vec3.From(Native.model3d_get_bone_world_angles(Raw, Bridge.FromString(name)));
		}
		/// <summary>Gets the weight of a named morph target, or zero if missing.</summary>
		public float GetMorphWeight(string name)
		{
			return Native.model3d_get_morph_weight(Raw, Bridge.FromString(name));
		}
		/// <summary>Overrides a named morph target’s weight. Returns false if missing.</summary>
		public bool SetMorphWeight(string name, float weight)
		{
			return Native.model3d_set_morph_weight(Raw, Bridge.FromString(name), weight) != 0;
		}
		/// <summary>Clears all morph weight overrides.</summary>
		public void ClearMorphWeights()
		{
			Native.model3d_clear_morph_weights(Raw);
		}
		/// <summary>Extracts root motion from a bone. Locked channels are removed from its animated pose. Pass an empty name to disable extraction.</summary>
		public bool SetRootMotionBone(string boneName, bool lockXZ = true, bool lockY = false, bool lockRotation = true)
		{
			return Native.model3d_set_root_motion_bone(Raw, Bridge.FromString(boneName), lockXZ ? 1 : 0, lockY ? 1 : 0, lockRotation ? 1 : 0) != 0;
		}
		/// <summary>Gets the last root motion translation delta in the configured bone’s parent space.</summary>
		public Vec3 GetRootMotionDeltaPosition()
		{
			return Vec3.From(Native.model3d_get_root_motion_delta_position(Raw));
		}
		/// <summary>Gets the last root motion rotation delta as XYZ Euler angles in degrees in the configured bone’s parent space.</summary>
		public Vec3 GetRootMotionDeltaAngles()
		{
			return Vec3.From(Native.model3d_get_root_motion_delta_angles(Raw));
		}
		/// <summary>Aims a bone’s local forward axis at a world-space target, with a maximum turn in degrees.</summary>
		public bool SetLookAt(string boneName, Vec3 targetWorldPos, float weight, float maxAngleDeg, Vec3 forwardAxis)
		{
			return Native.model3d_set_look_at(Raw, Bridge.FromString(boneName), targetWorldPos.Raw, weight, maxAngleDeg, forwardAxis.Raw) != 0;
		}
		/// <summary>Clears the look-at modifier on one bone, or all look-at modifiers for an empty name.</summary>
		public void ClearLookAt(string boneName = "")
		{
			Native.model3d_clear_look_at(Raw, Bridge.FromString(boneName));
		}
		/// <summary>Solves a two-bone chain toward a target with a pole position, both in world space.</summary>
		public bool SetTwoBoneIK(string endBoneName, Vec3 targetWorldPos, Vec3 poleWorldPos, float weight = 1.0f)
		{
			return Native.model3d_set_two_bone_i_k(Raw, Bridge.FromString(endBoneName), targetWorldPos.Raw, poleWorldPos.Raw, weight) != 0;
		}
		/// <summary>Clears the IK modifier on one end bone, or all two-bone IK modifiers for an empty name.</summary>
		public void ClearTwoBoneIK(string endBoneName = "")
		{
			Native.model3d_clear_two_bone_i_k(Raw, Bridge.FromString(endBoneName));
		}
		/// <summary>Adds spring simulation to a bone. Gravity is in world space.</summary>
		public bool AddSpringBone(string boneName, float stiffness, float damping, Vec3 gravity, float radius)
		{
			return Native.model3d_add_spring_bone(Raw, Bridge.FromString(boneName), stiffness, damping, gravity.Raw, radius) != 0;
		}
		/// <summary>Adds a spherical spring collider attached to a bone with a local offset.</summary>
		public bool AddSpringCollider(string boneName, Vec3 offset, float radius)
		{
			return Native.model3d_add_spring_collider(Raw, Bridge.FromString(boneName), offset.Raw, radius) != 0;
		}
		/// <summary>Clears all spring bones and spring colliders.</summary>
		public void ClearSpringBones()
		{
			Native.model3d_clear_spring_bones(Raw);
		}
		/// <summary>Creates a model from a glTF/GLB file.</summary>
		public Model3D(string path) : this(Native.model3d_new(Bridge.FromString(path))) { }
		public static Model3D? TryCreate(string path)
		{
			var raw = Native.model3d_new(Bridge.FromString(path));
			return raw == 0 ? null : new Model3D(raw);
		}
	}
} // namespace Dora
