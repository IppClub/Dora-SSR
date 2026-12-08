#[derive(Debug, Clone, PartialEq)]
pub enum PlaybackEvent {
	End(String),
	Loop(String),
	Marker(String, String),
}

#[derive(Debug, Clone)]
pub(super) struct Marker {
	pub time: f32,
	pub name: String,
}

#[derive(Debug, Clone)]
pub(super) struct Timeline {
	pub looping: bool,
	elapsed: f64,
	start_pending: bool,
}

impl Default for Timeline {
	fn default() -> Self {
		Self {
			looping: false,
			elapsed: 0.0,
			start_pending: false,
		}
	}
}

impl Timeline {
	pub fn elapsed(&self) -> f32 {
		self.elapsed as f32
	}

	pub fn start(&mut self, looping: bool, duration: f32, speed: f32) {
		*self = Self {
			looping,
			elapsed: if speed < 0.0 { duration as f64 } else { 0.0 },
			start_pending: true,
			..Self::default()
		};
	}

	pub fn seek(&mut self, time: f32, duration: f32) {
		self.start_pending = false;
		let time = time as f64;
		let duration = duration as f64;
		self.elapsed = if duration <= 0.0 {
			0.0
		} else if (0.0..=duration).contains(&time) {
			// Explicitly seeking to the last frame is valid even for looping clips.
			time
		} else {
			match self.looping {
				false => time.clamp(0.0, duration),
				true => time.rem_euclid(duration),
			}
		};
	}

	/// Advances the clip and returns the unused wall time on Once completion.
	/// Segments exclude their departure point and include their arrival point.
	pub fn advance(
		&mut self,
		delta: f64,
		speed: f32,
		duration: f32,
		name: &str,
		markers: &[Marker],
		events: &mut Vec<PlaybackEvent>,
	) -> Option<f64> {
		if self.start_pending {
			self.start_pending = false;
			emit_at(markers, self.elapsed, name, events);
		}
		let duration = duration as f64;
		if duration <= 0.0 {
			return (!self.looping).then_some(delta);
		}
		if speed == 0.0 || delta <= 0.0 {
			return None;
		}
		let rate = (speed as f64).abs();
		let mut travel = delta * rate;
		while travel > 0.0 {
			let forward = speed > 0.0;
			let boundary = if forward { duration } else { 0.0 };
			let distance = (boundary - self.elapsed).abs();
			let from = self.elapsed;
			if travel < distance {
				self.elapsed += if forward { travel } else { -travel };
				emit_between(markers, from, self.elapsed, name, events);
				return None;
			}
			self.elapsed = boundary;
			emit_between(markers, from, boundary, name, events);
			travel -= distance;
			match self.looping {
				false => return Some(travel / rate),
				true => {
					events.push(PlaybackEvent::Loop(name.to_owned()));
					self.elapsed = if forward { 0.0 } else { duration };
					emit_at(markers, self.elapsed, name, events);
				}
			}
		}
		None
	}
}

fn emit_at(markers: &[Marker], time: f64, clip: &str, events: &mut Vec<PlaybackEvent>) {
	let start = markers.partition_point(|marker| (marker.time as f64) < time);
	let end = markers.partition_point(|marker| (marker.time as f64) <= time);
	emit(&markers[start..end], clip, events);
}

fn emit_between(
	markers: &[Marker],
	from: f64,
	to: f64,
	clip: &str,
	events: &mut Vec<PlaybackEvent>,
) {
	if from < to {
		let start = markers.partition_point(|marker| marker.time as f64 <= from);
		let end = markers.partition_point(|marker| marker.time as f64 <= to);
		emit(&markers[start..end], clip, events);
	} else if to < from {
		let start = markers.partition_point(|marker| (marker.time as f64) < to);
		let mut end = markers.partition_point(|marker| (marker.time as f64) < from);
		while end > start {
			// Reverse the traversal, but keep registration order for equal timestamps.
			let time = markers[end - 1].time;
			let group = markers[start..end].partition_point(|marker| marker.time < time) + start;
			emit(&markers[group..end], clip, events);
			end = group;
		}
	}
}

fn emit(markers: &[Marker], clip: &str, events: &mut Vec<PlaybackEvent>) {
	events.extend(
		markers
			.iter()
			.map(|marker| PlaybackEvent::Marker(clip.to_owned(), marker.name.clone())),
	);
}

#[cfg(test)]
mod tests {
	use super::*;

	fn markers() -> Vec<Marker> {
		[
			(0.0, "start"),
			(0.25, "a"),
			(0.25, "b"),
			(0.75, "c"),
			(1.0, "end"),
		]
		.into_iter()
		.map(|(time, name)| Marker {
			time,
			name: name.to_owned(),
		})
		.collect()
	}

	fn labels(events: &[PlaybackEvent]) -> Vec<&str> {
		events
			.iter()
			.map(|event| match event {
				PlaybackEvent::Marker(clip, name) => {
					assert_eq!(clip, "clip");
					name.as_str()
				}
				PlaybackEvent::Loop(clip) => {
					assert_eq!(clip, "clip");
					"loop"
				}
				PlaybackEvent::End(_) => unreachable!(),
			})
			.collect()
	}

	#[test]
	fn once_markers_are_chronological_forward_and_reverse_stable_on_ties() {
		for (speed, expected) in [
			(1.0, ["start", "a", "b", "c", "end"]),
			(-1.0, ["end", "c", "a", "b", "start"]),
		] {
			let mut timeline = Timeline::default();
			timeline.start(false, 1.0, speed);
			let mut events = Vec::new();
			assert_eq!(
				timeline.advance(0.25, speed, 1.0, "clip", &markers(), &mut events),
				None
			);
			assert_eq!(
				timeline.advance(1.0, speed, 1.0, "clip", &markers(), &mut events),
				Some(0.25)
			);
			assert_eq!(labels(&events), expected);
		}
	}

	#[test]
	fn loop_markers_order_endpoint_loop_wrap_without_duplicates_in_both_directions() {
		for (speed, expected) in [
			(
				1.0,
				&["start", "a", "b", "c", "end", "loop", "start", "a", "b"][..],
			),
			(
				-1.0,
				&["end", "c", "a", "b", "start", "loop", "end", "c"][..],
			),
		] {
			let mut timeline = Timeline::default();
			timeline.start(true, 1.0, speed);
			let mut events = Vec::new();
			timeline.advance(1.0, speed, 1.0, "clip", &markers(), &mut events);
			timeline.advance(0.25, speed, 1.0, "clip", &markers(), &mut events);
			assert_eq!(labels(&events), expected);
			assert_eq!(timeline.elapsed(), if speed > 0.0 { 0.25 } else { 0.75 });
		}
	}

	#[test]
	fn seek_suppresses_markers_and_zero_duration_once_completes() {
		let mut timeline = Timeline::default();
		let mut events = Vec::new();
		timeline.start(false, 1.0, 1.0);
		timeline.seek(0.75, 1.0);
		timeline.advance(0.25, 1.0, 1.0, "clip", &markers(), &mut events);
		assert_eq!(labels(&events), ["end"]);
		events.clear();
		timeline.start(false, 0.0, 1.0);
		assert_eq!(
			timeline.advance(0.25, 1.0, 0.0, "clip", &markers()[..1], &mut events),
			Some(0.25)
		);
		assert_eq!(labels(&events), ["start"]);
	}
}
