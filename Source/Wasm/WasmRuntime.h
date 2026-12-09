/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#pragma once

#include <array>
#include <unordered_map>
#include "Support/Geometry.h"
#include "wasm3_cpp.h"

NS_DORA_BEGIN

class Scheduler;
class Async;
class WasmInstance;
class WasmRuntime;

class Git {
public:
	static bool isRepoPathAllowed(String repoPath);
	static int64_t run(String repoPath, String command, const std::function<void(String)>& callback, String optionsJSON = Slice::Empty);
	static bool cancel(int64_t jobId);
	static void shutdown();

private:
	struct GitHandle {
		int64_t jobId = 0;
		std::string repoPath;
		std::string kind;
		std::function<void(String)> callback;
		std::string lastStatus;
	};
	static int64_t runJob(int64_t jobId, String path, String kind, const std::function<void(String)>& callback);
	static std::string poll(int64_t jobId);
	static bool dispose(int64_t jobId);
	static std::unordered_map<int64_t, GitHandle>& handles();
};

using dora_val_t = std::variant<
	int64_t,
	double,
	bool,
	std::string,
	Object*,
	Vec2,
	Vec3,
	Size>;

using OptString = std::optional<Slice>;

class CallStack {
public:
	void push(uint64_t value);
	void push(int64_t value);
	void push(double value);
	void push(bool value);
	void push(String value);
	void push(Object* value);
	void push(const Vec2& value);
	void push(const Vec3& value);
	void push(const Size& value);
	void push_v(dora_val_t value);
	template <typename T>
	typename std::enable_if_t<
		!std::is_same_v<T, Slice>
		&& std::is_same_v<T, OptString>>
	push(const T& value) {
		if (value) {
			push(*value);
		}
	}
	bool empty() const;
	dora_val_t pop();
	dora_val_t& front();
	bool pop_bool_or(bool def);
	void clear();

private:
	std::deque<dora_val_t> _stack;
};

class WasmRuntime : public NonCopyable {
public:
	PROPERTY_READONLY_CALL(Scheduler*, PostScheduler);
	PROPERTY_READONLY_CALL(Scheduler*, Scheduler);
	PROPERTY_READONLY(uint32_t, MemorySize);
	virtual ~WasmRuntime();
	bool executeMainFile(String filename);
	void executeMainFileAsync(String filename, const std::function<void(bool)>& handler);
	void invoke(int32_t funcId);
	void deref(int32_t funcId);
	void scheduleUpdate();
	void unscheduleUpdate();
	void clear();
	static bool isInWasm();

	void buildWaAsync(String fullPath, const std::function<void(String)>& callback);
	void formatWaAsync(String fullPath, const std::function<void(String)>& callback);
	int64_t gitStartClone(String url, String path, String branch = Slice::Empty, String token = Slice::Empty, int depth = 0);
	int64_t gitStartPull(String path, String branch = Slice::Empty, String token = Slice::Empty, bool force = false);

protected:
	WasmRuntime();

private:
	uint8_t allocModuleId(WasmInstance* instance);
	void releaseModuleId(uint8_t moduleId);
	WasmInstance* getInstanceByFuncId(int32_t funcId) const;
	Ref<Scheduler> _scheduler;
	Ref<Scheduler> _postScheduler;
	std::shared_ptr<bool> _scheduling;
	std::vector<Own<WasmInstance>> _instances;
	std::array<WasmInstance*, 256> _instanceMap{};
	Async* _thread = nullptr;
	SINGLETON_REF(WasmRuntime, LuaEngine);
};

class WasmInstance : public NonCopyable {
public:
	class Scope {
	public:
		explicit Scope(WasmInstance* instance);
		~Scope();

	private:
		bool _active = false;
	};

	WasmInstance();
	~WasmInstance();
	void retainObject(Object* object);
	void releaseObject(Object* object);
	bool executeMainFile(String filename);
	void executeMainFileAsync(String filename, const std::function<void(bool)>& handler);
	void invokeLocal(int32_t funcId);
	void derefLocal(int32_t funcId);
	void clear();
	uint8_t* getMemoryAddress(int32_t wasmAddr);
	uint32_t getMemorySize() const noexcept;
	uint8_t getModuleId() const;
	void setModuleId(uint8_t moduleId);
	static WasmInstance* current();
	static void pushInstance(WasmInstance* instance);
	static void popInstance();

private:
	int32_t loadFuncs();
	bool _loading = false;
	Own<wasm3::environment> _env;
	Own<wasm3::runtime> _runtime;
	Own<wasm3::function> _callFunc;
	Own<wasm3::function> _derefFunc;
	std::pair<OwnArray<uint8_t>, size_t> _wasm;
	// Native references owned by exported handles in this Wasm instance.
	std::unordered_map<Object*, uint32_t> _objectReferences;
	uint8_t _moduleId = 0;
};

#define SharedWasmRuntime \
	Dora::Singleton<Dora::WasmRuntime>::shared()

NS_DORA_END
