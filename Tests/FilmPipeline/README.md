# Film pipeline regression tests

Run from the repository root after building Dora. Use an absolute path to the native executable if it is not on PATH. Run the projects one at a time with a graphics context. Each closes its own player. Check the PASS markers in the logs because Lua assertions may leave a process exit code of zero.

```sh
(cd Source/Rust && cargo test --offline --lib)
sh Tests/FilmPipeline/seek.sh
Dora --asset "$PWD/Tests/FilmPipeline"
Dora --asset "$PWD/Tests/Cine3DTransport"
Dora --asset "$PWD/Tests/PostProcess3D"
```

- **Rust** covers typed glTF channels, interpolation, shared buffers, memory accounting, joint remapping, palette invalidation and render statistics ordering. The ignored manual benchmark is optional.
- **seek.sh** verifies decoded and streamed PCM output, last-sample handling and stereo channel stride against a generated ramp. The standalone C++ test needs no audio device. With FFmpeg and its Vorbis, FLAC and libmp3lame encoders available the script also synthesizes compressed fixtures, comparing seeks against sequential decoding. The engine has no dependency on the test encoder.
- **FilmPipeline PASS** checks color after PNG save and reload for all supported target formats, raw byte counts, embedded zeros, validation, backpressure, cancellation and ordered delivery at 23.976 fps. A reported unsupported format is a skip, so check the individual PNG lines too.
- **Cine3DTransport PASS** checks event, track, audio, seek and terminal state behavior. The native test creates and removes a short silent WAV file.
- **PostProcess3D capture PASS** follows resolution and render checks. This includes a mixed 2D/3D scene and an isolated camera, verifies output pixels for exposure, bloom and supported depth blur, and exercises disposal and immediate reattachment.
