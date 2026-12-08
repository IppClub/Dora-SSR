use super::animation::AnimationClipData;
use std::sync::Arc;

#[derive(Debug, Clone, Default)]
pub(super) struct BlendSpace {
	points: Vec<(f32, Arc<AnimationClipData>)>,
	position: f32,
	weights: Vec<(usize, f32)>,
	phase: f64,
}

impl BlendSpace {
	pub fn add(&mut self, point: f32, clip: Arc<AnimationClipData>) {
		if let Some(entry) = self.points.iter_mut().find(|entry| entry.0 == point) {
			entry.1 = clip;
		} else {
			self.points.push((point, clip));
		}
		self.points.sort_by(|a, b| a.0.total_cmp(&b.0));
		self.reweight();
	}

	pub fn replace(&mut self, clip: &Arc<AnimationClipData>) {
		for (_, old) in &mut self.points {
			if old.name == clip.name {
				*old = clip.clone();
			}
		}
	}

	pub fn set_position(&mut self, position: f32) {
		if self.position != position {
			self.position = position;
			self.reweight();
		}
	}

	pub fn phase(&self) -> f64 {
		self.phase
	}

	pub fn seek(&mut self, phase: f64) {
		self.phase = phase.rem_euclid(1.0);
	}

	fn frequency(&self) -> f64 {
		self.weights
			.iter()
			.map(|&(index, weight)| {
				let duration = self.points[index].1.duration as f64;
				if duration > 0.0 {
					weight as f64 / duration
				} else {
					0.0
				}
			})
			.sum()
	}

	pub fn duration(&self) -> f64 {
		let frequency = self.frequency();
		if frequency > 0.0 {
			frequency.recip()
		} else {
			0.0
		}
	}

	pub fn advance(&mut self, delta: f64, speed: f32) -> i64 {
		let next = self.phase + delta * speed as f64 * self.frequency();
		self.seek(next);
		next.floor() as i64
	}

	pub fn samples(&self) -> impl Iterator<Item = (&AnimationClipData, f32, f32)> {
		self.weights.iter().map(|&(index, weight)| {
			let clip = &self.points[index].1;
			(clip.as_ref(), self.phase as f32 * clip.duration, weight)
		})
	}

	fn reweight(&mut self) {
		let end = self.points.len();
		self.weights = match end {
			0 => Vec::new(),
			1 => vec![(0, 1.0)],
			_ => {
				let x = self.position;
				let right = self.points.partition_point(|(p, _)| *p <= x);
				if right == 0 || right == end {
					vec![(right.saturating_sub(1), 1.0)]
				} else {
					let a = self.points[right - 1].0 as f64;
					let b = self.points[right].0 as f64;
					let t = ((x as f64 - a) / (b - a)) as f32;
					vec![(right - 1, 1.0 - t), (right, t)]
				}
			}
		};
		self.weights.retain(|&(_, weight)| weight > 0.0);
	}
}
