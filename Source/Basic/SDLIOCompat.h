#pragma once

#include "SDL.h"

#if SDL_VERSION_ATLEAST(3, 0, 0)

using DoraIO = SDL_IOStream;

inline DoraIO* doraIOFromFile(const char* file, const char* mode) {
	return SDL_IOFromFile(file, mode);
}

inline bool doraIOClose(DoraIO* io) {
	return SDL_CloseIO(io);
}

inline Sint64 doraIOSize(DoraIO* io) {
	return SDL_GetIOSize(io);
}

inline Sint64 doraIOSeek(DoraIO* io, Sint64 offset, int whence) {
	return SDL_SeekIO(io, offset, (SDL_IOWhence)whence);
}

inline size_t doraIORead(DoraIO* io, void* ptr, size_t size, size_t count) {
	return SDL_ReadIO(io, ptr, size * count);
}

inline size_t doraIOWrite(DoraIO* io, const void* ptr, size_t size, size_t count) {
	return SDL_WriteIO(io, ptr, size * count);
}

#define DORA_SEEK_SET SDL_IO_SEEK_SET
#define DORA_SEEK_CUR SDL_IO_SEEK_CUR
#define DORA_SEEK_END SDL_IO_SEEK_END

#else

using DoraIO = SDL_RWops;

inline DoraIO* doraIOFromFile(const char* file, const char* mode) {
	return SDL_RWFromFile(file, mode);
}

inline bool doraIOClose(DoraIO* io) {
	return SDL_RWclose(io) == 0;
}

inline Sint64 doraIOSize(DoraIO* io) {
	return SDL_RWsize(io);
}

inline Sint64 doraIOSeek(DoraIO* io, Sint64 offset, int whence) {
	return SDL_RWseek(io, offset, whence);
}

inline size_t doraIORead(DoraIO* io, void* ptr, size_t size, size_t count) {
	return SDL_RWread(io, ptr, size, count);
}

inline size_t doraIOWrite(DoraIO* io, const void* ptr, size_t size, size_t count) {
	return SDL_RWwrite(io, ptr, size, count);
}

#define DORA_SEEK_SET RW_SEEK_SET
#define DORA_SEEK_CUR RW_SEEK_CUR
#define DORA_SEEK_END RW_SEEK_END

#endif
