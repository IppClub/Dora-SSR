/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#pragma once

NS_DORA_BEGIN

// Owned by a single completion result, never by a global "last error" slot.
struct LoadDiagnostic {
	std::string code;
	std::string stage;
	std::string resourcePath;
	std::string message;
	std::shared_ptr<const LoadDiagnostic> cause;
};

using LoadError = std::shared_ptr<const LoadDiagnostic>;

inline LoadError makeLoadError(std::string code, std::string stage, std::string path, std::string message, LoadError cause = {}) {
	return std::make_shared<LoadDiagnostic>(LoadDiagnostic{std::move(code), std::move(stage), std::move(path), std::move(message), std::move(cause)});
}

NS_DORA_END
