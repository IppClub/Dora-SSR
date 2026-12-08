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
		public static extern int32_t camera3d_type();
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void camera3d_set_position(int64_t self, int64_t val);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t camera3d_get_position(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void camera3d_set_target(int64_t self, int64_t val);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t camera3d_get_target(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void camera3d_set_up(int64_t self, int64_t val);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t camera3d_get_up(int64_t self);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern void camera3d_look_at(int64_t self, int64_t position, int64_t target, int64_t up);
		[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
		public static extern int64_t camera3d_new(int64_t name);
	}
} // namespace Dora

namespace Dora
{
	/// <summary>A perspective camera with an editable eye and look-at target.</summary>
	public partial class Camera3D : Camera
	{
		public static new (int typeId, CreateFunc func) GetTypeInfo()
		{
			return (Native.camera3d_type(), From);
		}
		protected Camera3D(long raw) : base(raw) { }
		internal static new Camera3D From(long raw)
		{
			return new Camera3D(raw);
		}
		internal static new Camera3D? FromOpt(long raw)
		{
			return raw == 0 ? null : new Camera3D(raw);
		}
		/// <summary>The camera eye position.</summary>
		public Vec3 Position
		{
			set => Native.camera3d_set_position(Raw, value.Raw);
			get => Vec3.From(Native.camera3d_get_position(Raw));
		}
		/// <summary>The world-space look-at target.</summary>
		public Vec3 Target
		{
			set => Native.camera3d_set_target(Raw, value.Raw);
			get => Vec3.From(Native.camera3d_get_target(Raw));
		}
		/// <summary>The camera up direction.</summary>
		public Vec3 Up
		{
			set => Native.camera3d_set_up(Raw, value.Raw);
			get => Vec3.From(Native.camera3d_get_up(Raw));
		}
		/// <summary>Sets the eye, look-at target and up direction together.</summary>
		public void LookAt(Vec3 position, Vec3 target, Vec3 up)
		{
			Native.camera3d_look_at(Raw, position.Raw, target.Raw, up.Raw);
		}
		/// <summary>Creates a 3D camera.</summary>
		public Camera3D(string name) : this(Native.camera3d_new(Bridge.FromString(name))) { }
	}
} // namespace Dora
