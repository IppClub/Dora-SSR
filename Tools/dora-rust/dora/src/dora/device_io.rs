use super::{from_string, str_len, str_new, str_read, str_release, str_write, Texture2D};
use std::{marker::PhantomData, rc::Rc};
extern "C" {
    fn texture2d_update(texture: i64, data: i64) -> i32;
    fn device_close(id: i64);
    fn device_status(id: i64) -> i64;
    fn device_error(id: i64) -> i64;
    fn device_list(video: i32) -> i64;
    fn device_count(id: i64) -> i32;
    fn device_id(id: i64, index: i32) -> i32;
    fn device_label(id: i64, index: i32, position: i32) -> i64;
    fn microphone_open(rate: i32, channels: i32, name: i64) -> i64;
    fn video_capture_open(camera: i32, position: i64) -> i64;
    fn motion_sensor_open(gyro: i32) -> i64;
    fn device_read(id: i64) -> i64;
    fn video_capture_width(id: i64) -> i32;
    fn video_capture_height(id: i64) -> i32;
    fn video_capture_timestamp(id: i64) -> i64;
    fn motion_sensor_read(id: i64) -> i32;
    fn motion_sensor_axis(id: i64, axis: i32) -> f32;
    fn crypto_hmac_sha256(key: i64, data: i64) -> i64;
    fn texture2d_from_rgba(data: i64, w: i32, h: i32) -> i64;
    fn image_process(data: i64, w: i32, h: i32, qr: i32, background: i32) -> i64;
    fn image_decode_png_async(data: i64) -> i64;
    fn image_job_bytes(id: i64) -> i64;
    fn image_job_texture(id: i64) -> i64;
}

fn send(data: &[u8]) -> i64 {
    unsafe {
        let h = str_new(i32::try_from(data.len()).expect("buffer too large"));
        if !data.is_empty() {
            str_write(h, data.as_ptr().cast());
        }
        h
    }
}
fn take(h: i64) -> Option<Vec<u8>> {
    if h == 0 {
        return None;
    }
    unsafe {
        let mut bytes = vec![0; str_len(h) as usize];
        if !bytes.is_empty() {
            str_read(bytes.as_mut_ptr().cast(), h);
        }
        str_release(h);
        Some(bytes)
    }
}
fn text(h: i64) -> Option<String> {
    take(h).map(|v| String::from_utf8_lossy(&v).into_owned())
}

// Native sessions are bound to the engine thread and the owning Wasm instance.
struct Session {
    id: i64,
    _thread: PhantomData<Rc<()>>,
}
impl Drop for Session {
    fn drop(&mut self) {
        unsafe { device_close(self.id) }
    }
}
impl Session {
    fn new(id: i64) -> Result<Self, String> {
        let s = Self {
            id,
            _thread: PhantomData,
        };
        if let Some(e) = s.error() {
            Err(e)
        } else {
            Ok(s)
        }
    }
    fn error(&self) -> Option<String> {
        text(unsafe { device_error(self.id) })
    }
    fn state(&self) -> String {
        text(unsafe { device_status(self.id) }).unwrap_or_default()
    }
    fn label(&self, i: i32, position: bool) -> String {
        text(unsafe { device_label(self.id, i, position as i32) }).unwrap_or_default()
    }
}

pub struct Capture;
impl Capture {
    pub fn audio_devices() -> Result<Vec<String>, String> {
        AudioSession::devices()
    }
    pub fn video_devices() -> Result<Vec<VideoDevice>, String> {
        VideoSession::devices()
    }
    pub fn open_audio(
        rate: i32,
        channels: i32,
        name: Option<&str>,
    ) -> Result<AudioSession, String> {
        AudioSession::open(rate, channels, name)
    }
    pub fn open_video(position: &str) -> Result<VideoSession, String> {
        VideoSession::open(position)
    }
    pub fn open_video_id(id: u32) -> Result<VideoSession, String> {
        VideoSession::open_id(id)
    }
}
pub struct AudioSession(Session);
impl AudioSession {
    fn devices() -> Result<Vec<String>, String> {
        let list = Session::new(unsafe { device_list(0) })?;
        Ok((0..unsafe { device_count(list.id) })
            .map(|i| list.label(i, false))
            .collect())
    }
    fn open(rate: i32, channels: i32, name: Option<&str>) -> Result<Self, String> {
        Session::new(unsafe { microphone_open(rate, channels, from_string(name.unwrap_or(""))) })
            .map(Self)
    }
    /// Poll for interleaved PCM16LE. Check state when no data is available.
    pub fn read(&mut self) -> Result<Option<Vec<u8>>, String> {
        let data = take(unsafe { device_read(self.0.id) });
        self.0.error().map_or(Ok(data), Err)
    }
    pub fn state(&self) -> String {
        self.0.state()
    }
}

pub struct VideoDevice {
    pub id: u32,
    pub name: String,
    pub position: String,
}
pub struct VideoFrame {
    pub rgba: Vec<u8>,
    pub width: i32,
    pub height: i32,
    pub timestamp_us: i64,
}
pub struct VideoSession(Session);
impl VideoSession {
    fn devices() -> Result<Vec<VideoDevice>, String> {
        let list = Session::new(unsafe { device_list(1) })?;
        Ok((0..unsafe { device_count(list.id) })
            .map(|i| VideoDevice {
                id: unsafe { device_id(list.id, i) } as u32,
                name: list.label(i, false),
                position: list.label(i, true),
            })
            .collect())
    }
    fn open(position: &str) -> Result<Self, String> {
        Session::new(unsafe { video_capture_open(0, from_string(position)) }).map(Self)
    }
    fn open_id(id: u32) -> Result<Self, String> {
        if id == 0 {
            return Err("invalid camera ID".into());
        }
        Session::new(unsafe { video_capture_open(id as i32, from_string("default")) }).map(Self)
    }
    pub fn read(&mut self) -> Result<Option<VideoFrame>, String> {
        let id = self.0.id;
        unsafe {
            if let Some(rgba) = take(device_read(id)) {
                Ok(Some(VideoFrame {
                    rgba,
                    width: video_capture_width(id),
                    height: video_capture_height(id),
                    timestamp_us: video_capture_timestamp(id),
                }))
            } else {
                self.0.error().map_or(Ok(None), Err)
            }
        }
    }
    pub fn state(&self) -> String {
        self.0.state()
    }
}

pub enum MotionKind {
    Accelerometer,
    Gyroscope,
}
pub struct MotionSensor(Session);
impl MotionSensor {
    pub fn open(kind: MotionKind) -> Result<Self, String> {
        Session::new(unsafe { motion_sensor_open(matches!(kind, MotionKind::Gyroscope) as i32) })
            .map(Self)
    }
    /// Returns x, y, z and timestamp in microseconds (zero if unavailable).
    pub fn read(&mut self) -> Result<(f32, f32, f32, i64), String> {
        let id = self.0.id;
        unsafe {
            if motion_sensor_read(id) == 0 {
                return Err(self.0.error().unwrap_or_else(|| "unavailable".into()));
            }
            Ok((
                motion_sensor_axis(id, 0),
                motion_sensor_axis(id, 1),
                motion_sensor_axis(id, 2),
                0,
            ))
        }
    }
}

pub struct Crypto;
impl Crypto {
    pub fn hmac_sha256(key: &[u8], data: &[u8]) -> Option<String> {
        text(unsafe { crypto_hmac_sha256(send(key), send(data)) })
    }
}

pub struct ImageJob<T> {
    session: Session,
    read: fn(i64) -> Option<T>,
}
impl<T> ImageJob<T> {
    pub fn is_completed(&self) -> bool {
        self.session.state() == "done"
    }
    pub fn result(&self) -> Option<T> {
        (self.read)(self.session.id)
    }
}
fn process(pixels: &[u8], width: i32, height: i32, qr: bool) -> Result<ImageJob<Vec<u8>>, String> {
    Ok(ImageJob {
        session: Session::new(unsafe { image_process(send(pixels), width, height, qr as i32, 1) })?,
        read: |id| take(unsafe { image_job_bytes(id) }),
    })
}
impl Texture2D {
    pub fn update(&mut self, rgba: &[u8]) -> bool {
        use super::IObject;
        unsafe { texture2d_update(self.raw(), send(rgba)) != 0 }
    }
    pub fn from_rgba(rgba: &[u8], width: i32, height: i32) -> Option<Texture2D> {
        Texture2D::from(unsafe { texture2d_from_rgba(send(rgba), width, height) })
    }
}
pub struct Codec;
impl Codec {
    pub fn decode_image_async(data: &[u8]) -> Result<ImageJob<Texture2D>, String> {
        Ok(ImageJob {
            session: Session::new(unsafe { image_decode_png_async(send(data)) })?,
            read: |id| Texture2D::from(unsafe { image_job_texture(id) }),
        })
    }
    pub fn encode_jpeg(rgba: &[u8], width: i32, height: i32) -> Option<Vec<u8>> {
        take(unsafe { image_process(send(rgba), width, height, 0, 0) })
    }
    pub fn encode_jpeg_async(
        rgba: &[u8],
        width: i32,
        height: i32,
    ) -> Result<ImageJob<Vec<u8>>, String> {
        process(rgba, width, height, false)
    }

    pub fn decode_qr(pixels: &[u8], width: i32, height: i32) -> Option<Vec<u8>> {
        take(unsafe { image_process(send(pixels), width, height, 1, 0) })
    }
    pub fn decode_qr_async(
        pixels: &[u8],
        width: i32,
        height: i32,
    ) -> Result<ImageJob<Vec<u8>>, String> {
        process(pixels, width, height, true)
    }
}
