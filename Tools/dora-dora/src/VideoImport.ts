/* Copyright (c) 2026 Li Jin <dragon-fly@qq.com>
 * SPDX-License-Identifier: MIT */
// Vite's worker URL import supplies the default export, rather than worker.js.
// oxlint-disable-next-line import/default
import workerURL from '@ffmpeg/ffmpeg/worker?worker&url';

export const MAX_VIDEO_BYTES = 256 * 1024 * 1024;
export type VideoPhase = 'videoLoading' | 'videoConverting';
export type VideoFailure = 'videoTooLarge' | 'videoUnsupported' | 'videoFailed' | 'videoLoadFailed' | 'videoBusy';

export class VideoImportError extends Error {
	constructor(public readonly reason: VideoFailure) { super(reason); }
}

let converting = false;

export async function convertVideo(file: File, signal: AbortSignal, progress: (phase: VideoPhase, percent: number) => void): Promise<File> {
	signal.throwIfAborted();
	if (file.size > MAX_VIDEO_BYTES) throw new VideoImportError('videoTooLarge');
	if (converting) throw new VideoImportError('videoBusy');
	converting = true;
	let terminate: (() => void) | undefined;
	let loadTimer: ReturnType<typeof setTimeout> | undefined;
	let phase: VideoPhase = 'videoLoading';
	try {
		progress(phase, 0);
		const { FFmpeg } = await import('@ffmpeg/ffmpeg');
		signal.throwIfAborted();
		const ffmpeg = new FFmpeg();
		terminate = () => ffmpeg.terminate();
		signal.addEventListener('abort', terminate, { once: true });
		const base = new URL(`${import.meta.env.BASE_URL}video-converter/`, window.location.href);
		await Promise.race([ffmpeg.load({
			classWorkerURL: workerURL,
			coreURL: new URL('ffmpeg-core.js', base).href,
			wasmURL: new URL('ffmpeg-core.wasm', base).href,
		}), new Promise<never>((_, reject) => {
			loadTimer = setTimeout(() => reject(new VideoImportError('videoLoadFailed')), 60_000);
		})]);
		clearTimeout(loadTimer);
		phase = 'videoConverting';
		progress(phase, 0);
		await ffmpeg.writeFile('input.mp4', new Uint8Array(await file.arrayBuffer()));
		signal.throwIfAborted();
		const probe = await ffmpeg.ffprobe(['-v', 'error', '-show_entries', 'stream=codec_type,codec_name', '-of', 'json', '-o', 'probe.json', 'input.mp4']);
		if (probe !== 0) throw new VideoImportError('videoUnsupported');
		const info = JSON.parse(await ffmpeg.readFile('probe.json', 'utf8') as string) as {
			streams: Array<{ codec_type: string; codec_name: string }>;
		};
		const video = info.streams.find(stream => stream.codec_type === 'video');
		const audio = info.streams.find(stream => stream.codec_type === 'audio');
		if (video?.codec_name !== 'h264' || (audio && audio.codec_name !== 'aac')) {
			throw new VideoImportError('videoUnsupported');
		}
		ffmpeg.on('progress', ({ progress: fraction }) => {
			if (Number.isFinite(fraction)) progress(phase, Math.max(0, Math.min(99, fraction * 100)));
		});
		const result = await ffmpeg.exec([
			'-i', 'input.mp4', '-map', '0:v:0', '-map', '0:a:0?', '-sn', '-dn',
			'-c:v', 'libtheora', '-q:v', '7', '-pix_fmt', 'yuv420p',
			'-c:a', 'libvorbis', '-q:a', '4', 'output.ogv',
		]);
		if (result !== 0) throw new VideoImportError('videoFailed');
		const data = await ffmpeg.readFile('output.ogv');
		signal.throwIfAborted();
		if (!(data instanceof Uint8Array) || data.length === 0) throw new VideoImportError('videoFailed');
		return new File([data as Uint8Array<ArrayBuffer>], file.name.replace(/\.mp4$/i, '.ogv'), { type: 'video/ogg' });
	} catch (error) {
		signal.throwIfAborted();
		if (error instanceof VideoImportError) throw error;
		throw new VideoImportError(phase === 'videoLoading' ? 'videoLoadFailed' : 'videoFailed');
	} finally {
		clearTimeout(loadTimer);
		if (terminate) signal.removeEventListener('abort', terminate);
		terminate?.();
		converting = false;
	}
}
