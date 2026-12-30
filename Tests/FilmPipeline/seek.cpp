// Exercise the actual PCM decoder and the decoded wave without an audio device.
#include "soloud.h"
#include "soloud_wav.h"
#include "soloud_wavstream.h"
#include <algorithm>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <limits>
#include <memory>
#include <vector>

void soloud_stop_voice(uint32_t) {}

namespace SoLoud {
result null_init(Soloud*, unsigned int, unsigned int, unsigned int, unsigned int) {
	return NOT_IMPLEMENTED;
}
}

static constexpr unsigned frames = 48000 * 24;
static int16_t sample(unsigned frame, unsigned ch) {
	return int16_t((frame * 37 + ch * 491) % 30000);
}

static void check(SoLoud::AudioSource& audio) {
	std::unique_ptr<SoLoud::AudioSourceInstance> instance(audio.createInstance());
	instance->init(audio, 0);
	float output[2 * 640], scratch[2048];
	for (float speed : {0.5f, 2.0f, 1.0f}) {
		instance->mSamplerate = speed * instance->mBaseSamplerate;
		for (double time : {20., 20.-1./60, 20., 1.25, 24., 24.5, 23.999, 0.}) {
			assert(instance->seek(time, scratch, 2048) == SoLoud::SO_NO_ERROR);
			auto pos = std::min(frames, unsigned(48000 * time));
			assert(std::abs(instance->mStreamPosition - pos / 48000.) < 1e-8);
			std::fill_n(output, 1280, -5.f);
			unsigned n = instance->getAudio(output, 530, 640);
			assert(n == std::min(frames - pos, 530u));
			for (unsigned ch = 0; ch < 2; ++ch) {
				for (unsigned i = 0; i < n; ++i)
					assert(std::abs(output[ch * 640 + i] - sample(pos + i, ch) / 32768.f) < 0.00004f);
				assert(output[ch * 640 + n] == -5.f);
			}
			assert(instance->hasEnded() == (pos + n == frames));
		}
		assert(instance->seek(-1., scratch, 2048) == SoLoud::INVALID_PARAMETER);
		assert(instance->seek(std::numeric_limits<double>::infinity(), scratch, 2048) == SoLoud::INVALID_PARAMETER);
	}
}

// Compare seeks with a sequential decode of the same compressed input. This
// includes codec delay, padding and any samples dropped at the start of Vorbis.
static void checkCompressed(SoLoud::WavStream& stream) {
	assert(stream.mChannels == 2);
	const unsigned count = stream.mSampleCount;
	const double rate = stream.mBaseSamplerate;
	std::unique_ptr<SoLoud::AudioSourceInstance> voice(stream.createInstance());
	voice->init(stream, 0);
	std::vector<float> pcm(count * 2);
	const unsigned decoded = voice->getAudio(pcm.data(), count, count);
	assert(decoded > rate * 21);
	assert(voice->hasEnded());
	float output[2 * 640];
	for (float speed : {0.5f, 2.0f, 1.0f}) {
		voice->mSamplerate = speed * voice->mBaseSamplerate;
		for (double time : {20., 20.-1./60, 20., 1.25, 21.33, 0.001, (count + 1.) / rate,
			(decoded - 47.75) / rate, 0.}) {
			assert(voice->seek(time, nullptr, 0) == SoLoud::SO_NO_ERROR);
			auto pos = std::min(count, unsigned(time * rate));
			assert(std::abs(voice->mStreamPosition - pos / rate) < 1e-8);
			std::fill_n(output, 1280, -5.f);
			unsigned n = voice->getAudio(output, 530, 640);
			assert(n == std::min(decoded - std::min(decoded, pos), 530u));
			for (unsigned ch = 0; ch < 2; ++ch) {
				for (unsigned i = 0; i < n; ++i) {
					assert(std::abs(output[ch * 640 + i] - pcm[ch * count + pos + i]) < 1e-5f);
				}
				assert(output[ch * 640 + n] == -5.f);
			}
			assert(voice->hasEnded() == (pos + n >= decoded));
		}
		assert(voice->rewind() == SoLoud::SO_NO_ERROR);
		assert(voice->getAudio(output, 16, 640) == 16);
		assert(std::equal(output, output + 16, pcm.data()));
	}
}

static std::vector<unsigned char> makeWav(unsigned count, unsigned channels) {
	const unsigned bytes = channels * 2;
	std::vector<unsigned char> wav(44 + count * bytes);
	std::memcpy(wav.data(), "RIFF    WAVEfmt ", 16);
	std::memcpy(wav.data() + 36, "data", 4);
	auto put = [&](unsigned at, uint32_t value, int bytes = 4) {
		for (int n = 0; n < bytes; ++n) wav[at + n] = (value >> (8 * n)) & 255;
	};
	put(4, wav.size()-8); put(16, 16); put(20, 1, 2); put(22, channels, 2);
	put(24, 48000); put(28, 48000 * bytes); put(32, bytes, 2); put(34, 16, 2); put(40, count * bytes);
	for (unsigned i = 0; i < count; ++i)
		for (unsigned ch = 0; ch < channels; ++ch) put(44 + i * bytes + ch * 2, sample(i, ch), 2);
	return wav;
}

static void checkUnavailable(SoLoud::WavStream& stream) {
	std::unique_ptr<SoLoud::AudioSourceInstance> voice(stream.createInstance());
	voice->init(stream, 0);
	float output[2];
	assert(voice->seek(0, nullptr, 0) == SoLoud::FILE_LOAD_FAILED);
	assert(voice->getAudio(output, 1, 1) == 0);
	assert(voice->hasEnded());
}

static void checkShortRead() {
	auto wav = makeWav(600, MAX_CHANNELS + 2);
	SoLoud::WavStream stream;
	assert(stream.loadMem(wav.data(), wav.size(), false, false) == SoLoud::SO_NO_ERROR);
	assert(stream.mChannels == MAX_CHANNELS);
	// Simulate a stream that ends before its declared frame count.
	stream.mSampleCount += 20;
	std::unique_ptr<SoLoud::AudioSourceInstance> voice(stream.createInstance());
	voice->init(stream, 0);
	float output[MAX_CHANNELS * 640];
	std::fill_n(output, MAX_CHANNELS * 640, -5.f);
	assert(voice->getAudio(output, 620, 640) == 600);
	assert(voice->hasEnded());
	assert(voice->getAudio(output, 1, 640) == 0);
	for (unsigned ch = 0; ch < MAX_CHANNELS; ++ch) {
		for (unsigned i = 0; i < 600; ++i)
			assert(std::abs(output[ch * 640 + i] - sample(i, ch) / 32768.f) < 0.00004f);
		assert(output[ch * 640 + 600] == -5.f);
	}
	voice.reset();
	wav[0] = 0; // Decoder initialization fails after the file was parsed.
	checkUnavailable(stream);
}

int main(int argc, char** argv) {
	auto wav = makeWav(frames, 2);
	SoLoud::WavStream stream;
	SoLoud::Wav decoded;
	assert(stream.loadMem(wav.data(), wav.size(), false, false) == SoLoud::SO_NO_ERROR);
	assert(decoded.loadMem(wav.data(), wav.size(), false, false) == SoLoud::SO_NO_ERROR);
	check(stream);
	check(decoded);
	checkShortRead();
	for (int i = 1; i < argc; ++i) {
		SoLoud::WavStream compressed;
		assert(compressed.load(argv[i]) == SoLoud::SO_NO_ERROR);
		checkCompressed(compressed);
		compressed.mFilename[0] = 0; // File cannot be reopened at play time.
		checkUnavailable(compressed);
		assert(compressed.loadToMem(argv[i]) == SoLoud::SO_NO_ERROR);
		checkCompressed(compressed);
	}
}
