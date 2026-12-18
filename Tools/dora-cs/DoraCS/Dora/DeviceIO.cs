using System;
using System.Runtime.InteropServices;
using System.Text;

namespace Dora;

internal static partial class Native
{
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern int texture2d_update(long texture, long data);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern void device_close(long id);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long device_status(long id);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long device_error(long id);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long device_list(int video);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern int device_count(long id);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern int device_id(long id, int index);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long device_label(long id, int index, int position);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long microphone_open(int rate, int channels, long name);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long video_capture_open(int camera, long position);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long motion_sensor_open(int gyro);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long device_read(long id);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern int video_capture_width(long id);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern int video_capture_height(long id);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long video_capture_timestamp(long id);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern int motion_sensor_read(long id);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern float motion_sensor_axis(long id, int axis);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long crypto_hmac_sha256(long key, long data);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long texture2d_from_rgba(long data, int w, int h);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long image_process(long data, int w, int h, int qr, int background);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long image_decode_png_async(long data);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long image_job_bytes(long id);
	[DllImport(Dll, CallingConvention = CallingConvention.Cdecl)]
	internal static extern long image_job_texture(long id);
}

internal static class DeviceBytes
{
	internal static unsafe long Send(byte[] data)
	{
		var handle = Native.str_new(data.Length);
		if (data.Length != 0)
			fixed (byte* ptr = data) Native.str_write(handle, (IntPtr)ptr);
		return handle;
	}

	internal static unsafe byte[]? Take(long handle)
	{
		if (handle == 0) return null;
		try
		{
			var bytes = new byte[Native.str_len(handle)];
			if (bytes.Length != 0)
				fixed (byte* ptr = bytes) Native.str_read((IntPtr)ptr, handle);
			return bytes;
		}
		finally { Native.str_release(handle); }
	}

	internal static string? Text(long handle) =>
		Take(handle) is byte[] bytes ? Encoding.UTF8.GetString(bytes) : null;
}

/// <summary>Use and dispose sessions on Dora's logic thread.</summary>
public abstract class DeviceSession : IDisposable
{
	private long handle;
	private readonly int thread = Environment.CurrentManagedThreadId;
	internal long Id
	{
		get
		{
			if (handle == 0) throw new ObjectDisposedException(GetType().Name);
			if (thread != Environment.CurrentManagedThreadId)
				throw new InvalidOperationException("Use the session on its original logic thread.");
			return handle;
		}
	}

	internal DeviceSession(long id)
	{
		handle = id;
		if (Error is string message)
		{
			Dispose();
			throw new InvalidOperationException(message);
		}
	}

	public string State => DeviceBytes.Text(Native.device_status(Id))!;
	public string? Error => DeviceBytes.Text(Native.device_error(Id));
	public void Dispose()
	{
		if (handle == 0) return;
		Native.device_close(Id);
		handle = 0;
	}
	public void Close() => Dispose();
}

internal sealed class DeviceList : DeviceSession
{
	internal DeviceList(bool video) : base(Native.device_list(video ? 1 : 0)) { }
	internal int Count => Native.device_count(Id);
	internal string Label(int index, bool position = false) =>
		DeviceBytes.Text(Native.device_label(Id, index, position ? 1 : 0))!;
}

public static class Capture
{
	public static string[] AudioDevices() => AudioSession.Devices();
	public static VideoSession.Device[] VideoDevices() => VideoSession.Devices();
	public static AudioSession OpenAudio(int rate = 48000, int channels = 1, string name = "") =>
		new(Native.microphone_open(rate, channels, Bridge.FromString(name)));
	public static VideoSession OpenVideo(string position = "default") =>
		new(Native.video_capture_open(0, Bridge.FromString(position)));
	public static VideoSession OpenVideo(uint id) => id == 0
		? throw new ArgumentOutOfRangeException(nameof(id))
		: new(Native.video_capture_open(unchecked((int)id), Bridge.FromString("default")));
}

public sealed class AudioSession : DeviceSession
{
	internal AudioSession(long id) : base(id) { }
	internal static string[] Devices()
	{
		using var list = new DeviceList(false);
		var names = new string[list.Count];
		for (int i = 0; i < names.Length; ++i) names[i] = list.Label(i);
		return names;
	}
	/// <summary>Returns interleaved PCM16LE or null. Inspect State and Error after polling.</summary>
	public byte[]? Read() => DeviceBytes.Take(Native.device_read(Id));
}

public sealed class VideoSession : DeviceSession
{
	public readonly record struct Device(uint Id, string Name, string Position);
	public readonly record struct Frame(byte[] Rgba, int Width, int Height, long TimestampUs);
	internal VideoSession(long id) : base(id) { }
	internal static Device[] Devices()
	{
		using var list = new DeviceList(true);
		var devices = new Device[list.Count];
		for (int i = 0; i < devices.Length; ++i)
			devices[i] = new(unchecked((uint)Native.device_id(list.Id, i)), list.Label(i), list.Label(i, true));
		return devices;
	}
	public Frame? Read()
	{
		var rgba = DeviceBytes.Take(Native.device_read(Id));
		return rgba == null ? null : new Frame(rgba, Native.video_capture_width(Id),
			Native.video_capture_height(Id), Native.video_capture_timestamp(Id));
	}
}

public sealed class MotionSensor : DeviceSession
{
	public enum Kind { Accelerometer, Gyroscope }
	private MotionSensor(long id) : base(id) { }
	public static MotionSensor Open(Kind kind) => new(Native.motion_sensor_open((int)kind));
	public (float X, float Y, float Z, long TimestampUs)? Read() =>
		Native.motion_sensor_read(Id) == 0 ? null :
			(Native.motion_sensor_axis(Id, 0), Native.motion_sensor_axis(Id, 1), Native.motion_sensor_axis(Id, 2), 0L);
}

public static class Crypto
{
	public static string? HmacSha256(byte[] key, byte[] data)
	{
		ArgumentNullException.ThrowIfNull(data);
		return DeviceBytes.Text(Native.crypto_hmac_sha256(DeviceBytes.Send(key), DeviceBytes.Send(data)));
	}
}

public sealed class ImageJob<T> : DeviceSession where T : class
{
	private readonly Func<long, T?> read;
	internal ImageJob(long id, Func<long, T?> read) : base(id) => this.read = read;
	public bool IsCompleted => State == "done";
	public T? Result => IsCompleted ? read(Id) : throw new InvalidOperationException("Job still pending.");
}

public partial class Texture2D
{
	public bool Update(byte[] rgba) => Native.texture2d_update(Raw, DeviceBytes.Send(rgba)) != 0;
	public static Texture2D? FromRgba(byte[] rgba, int width, int height) =>
		Texture2D.FromOpt(Native.texture2d_from_rgba(DeviceBytes.Send(rgba), width, height));
}

public static class Codec
{
	public static ImageJob<Texture2D> DecodeImageAsync(byte[] data) =>
		new(Native.image_decode_png_async(DeviceBytes.Send(data)), id => Texture2D.FromOpt(Native.image_job_texture(id)));
	public static byte[]? EncodeJpeg(byte[] rgba, int width, int height) =>
		DeviceBytes.Take(Native.image_process(DeviceBytes.Send(rgba), width, height, 0, 0));
	public static ImageJob<byte[]> EncodeJpegAsync(byte[] rgba, int width, int height) =>
		new(Native.image_process(DeviceBytes.Send(rgba), width, height, 0, 1), id => DeviceBytes.Take(Native.image_job_bytes(id)));

	public static byte[]? DecodeQR(byte[] pixels, int width, int height) =>
		DeviceBytes.Take(Native.image_process(DeviceBytes.Send(pixels), width, height, 1, 0));
	public static ImageJob<byte[]> DecodeQRAsync(byte[] pixels, int width, int height) =>
		new(Native.image_process(DeviceBytes.Send(pixels), width, height, 1, 1), id => DeviceBytes.Take(Native.image_job_bytes(id)));
}
