/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#pragma once

#include "Cache/LoadDiagnostic.h"

NS_DORA_BEGIN

class Texture2D;

struct Cache {
	static bool load(String filename);
	static void loadAsync(String filename, const std::function<void(bool)>& callback);
	static void loadAsyncWithDiagnostic(String filename, const std::function<void(bool, LoadError)>& callback);
	static String getLoadState(String filename);
	static std::string getLoadDiagnostics(String filename);
	static bool cancelLoad(String filename);
	static void setModel3DBudget(uint64_t bytes);
	static uint64_t getModel3DBudget();
	static uint64_t getModel3DUsage();
	static uint32_t getModel3DCount();
	static void update(String filename, String content);
	static void update(String filename, Texture2D* texture);
	static void unload();
	static bool unload(String name);
	static void removeUnused();
	static void removeUnused(String type);
};

NS_DORA_END
