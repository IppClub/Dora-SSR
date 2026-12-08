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
		public static extern int32_t tween3d_type();
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void tween3d_set_speed(int64_t self, float val);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern float tween3d_get_speed(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t tween3d_is_running(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int32_t tween3d_is_paused(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_delay(int64_t self, float seconds);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_to_position(int64_t self, int64_t target, int64_t endPos, float duration, int32_t easing);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_to_angles(int64_t self, int64_t target, int64_t endAngles, float duration, int32_t easing);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_to_scale(int64_t self, int64_t target, int64_t endScale, float duration, int32_t easing);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_to_camera_look_at(int64_t self, int64_t camera, int64_t endPos, int64_t endTarget, float duration, int32_t easing);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_to_base_color(int64_t self, int64_t material, int32_t endColor, float duration, int32_t easing);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_to_emissive(int64_t self, int64_t material, int32_t endColor, float endIntensity, float duration, int32_t easing);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_to_morph_weight(int64_t self, int64_t model, int64_t targetName, float endWeight, float duration, int32_t easing);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_to_number(int64_t self, float start, float stop, float duration, int32_t func0, int64_t stack0, int32_t easing);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_call(int64_t self, int32_t func0);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_parallel(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_chain(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_set_loops(int64_t self, int32_t count);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void tween3d_pause(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void tween3d_resume(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void tween3d_kill(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void tween3d_on_finished(int64_t self, int32_t func0);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t tween3d_new();
	}
} // namespace Dora

namespace Dora
{
	/// <summary>A composable sequence of scheduled 3D tweens and callbacks.</summary>
	public partial class Tween3D : Object
	{
		public static new (int typeId, CreateFunc func) GetTypeInfo()
		{
			return (Native.tween3d_type(), From);
		}
		protected Tween3D(long raw) : base(raw) { }
		internal static new Tween3D From(long raw)
		{
			return new Tween3D(raw);
		}
		internal static new Tween3D? FromOpt(long raw)
		{
			return raw == 0 ? null : new Tween3D(raw);
		}
		/// <summary>Playback speed, clamped to a nonnegative value.</summary>
		public float Speed
		{
			set => Native.tween3d_set_speed(Raw, value);
			get => Native.tween3d_get_speed(Raw);
		}
		/// <summary>Whether this tween is still scheduled.</summary>
		public bool IsRunning
		{
			get => Native.tween3d_is_running(Raw) != 0;
		}
		/// <summary>Whether this tween is paused.</summary>
		public bool IsPaused
		{
			get => Native.tween3d_is_paused(Raw) != 0;
		}
		/// <summary>Waits for the given time in seconds.</summary>
		public Tween3D Delay(float seconds)
		{
			return Tween3D.From(Native.tween3d_delay(Raw, seconds));
		}
		/// <summary>Tweens a node's local position.</summary>
		public Tween3D ToPosition(Node3D target, Vec3 endPos, float duration, EaseType easing = EaseType.Linear)
		{
			return Tween3D.From(Native.tween3d_to_position(Raw, target.Raw, endPos.Raw, duration, (int)easing));
		}
		/// <summary>Tweens local Euler angles in degrees along the shortest arc on each axis.</summary>
		public Tween3D ToAngles(Node3D target, Vec3 endAngles, float duration, EaseType easing = EaseType.Linear)
		{
			return Tween3D.From(Native.tween3d_to_angles(Raw, target.Raw, endAngles.Raw, duration, (int)easing));
		}
		/// <summary>Tweens a node's local scale.</summary>
		public Tween3D ToScale(Node3D target, Vec3 endScale, float duration, EaseType easing = EaseType.Linear)
		{
			return Tween3D.From(Native.tween3d_to_scale(Raw, target.Raw, endScale.Raw, duration, (int)easing));
		}
		/// <summary>Tweens a camera's eye and look-at target, preserving its up vector.</summary>
		public Tween3D ToCameraLookAt(Camera3D camera, Vec3 endPos, Vec3 endTarget, float duration, EaseType easing = EaseType.Linear)
		{
			return Tween3D.From(Native.tween3d_to_camera_look_at(Raw, camera.Raw, endPos.Raw, endTarget.Raw, duration, (int)easing));
		}
		/// <summary>Tweens a material's RGBA base color.</summary>
		public Tween3D ToBaseColor(Material3D material, Color endColor, float duration, EaseType easing = EaseType.Linear)
		{
			return Tween3D.From(Native.tween3d_to_base_color(Raw, material.Raw, (int)endColor.ToARGB(), duration, (int)easing));
		}
		/// <summary>Tweens a material's emissive color and intensity.</summary>
		public Tween3D ToEmissive(Material3D material, Color3 endColor, float endIntensity, float duration, EaseType easing = EaseType.Linear)
		{
			return Tween3D.From(Native.tween3d_to_emissive(Raw, material.Raw, (int)endColor.ToRGB(), endIntensity, duration, (int)easing));
		}
		/// <summary>Tweens the weight of a named morph target.</summary>
		public Tween3D ToMorphWeight(Model3D model, string targetName, float endWeight, float duration, EaseType easing = EaseType.Linear)
		{
			return Tween3D.From(Native.tween3d_to_morph_weight(Raw, model.Raw, Bridge.FromString(targetName), endWeight, duration, (int)easing));
		}
		/// <summary>Calls an updater with an eased value from start to stop.</summary>
		public Tween3D ToNumber(float start, float stop, float duration, System.Action<float> updater, EaseType easing = EaseType.Linear)
		{
			var stack0 = new CallStack();
			var stack_raw0 = stack0.Raw;
			var func_id0 = Bridge.PushFunction(() =>
			{
				updater(stack0.PopF32());
			});
			return Tween3D.From(Native.tween3d_to_number(Raw, start, stop, duration, func_id0, stack_raw0, (int)easing));
		}
		/// <summary>Calls a function once when this step begins.</summary>
		public Tween3D Call(System.Action callback)
		{
			var func_id0 = Bridge.PushFunction(() =>
			{
				callback();
			});
			return Tween3D.From(Native.tween3d_call(Raw, func_id0));
		}
		/// <summary>Adds subsequent steps to the current group until chain is called.</summary>
		public Tween3D Parallel()
		{
			return Tween3D.From(Native.tween3d_parallel(Raw));
		}
		/// <summary>Starts a new group with the next step and restores sequential appending.</summary>
		public Tween3D Chain()
		{
			return Tween3D.From(Native.tween3d_chain(Raw));
		}
		/// <summary>Sets extra repeats. Zero plays once and negative repeats forever.</summary>
		public Tween3D SetLoops(int count)
		{
			return Tween3D.From(Native.tween3d_set_loops(Raw, count));
		}
		/// <summary>Pauses this tween.</summary>
		public void Pause()
		{
			Native.tween3d_pause(Raw);
		}
		/// <summary>Resumes this tween.</summary>
		public void Resume()
		{
			Native.tween3d_resume(Raw);
		}
		/// <summary>Stops and releases this tween without firing finish handlers.</summary>
		public void Kill()
		{
			Native.tween3d_kill(Raw);
		}
		/// <summary>Adds a handler to run after natural completion.</summary>
		public void OnFinished(System.Action handler)
		{
			var func_id0 = Bridge.PushFunction(() =>
			{
				handler();
			});
			Native.tween3d_on_finished(Raw, func_id0);
		}
		/// <summary>Creates a tween scheduled on the Director's scheduler.</summary>
		public Tween3D() : this(Native.tween3d_new()) { }
	}
} // namespace Dora
