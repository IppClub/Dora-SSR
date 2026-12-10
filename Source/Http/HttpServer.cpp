/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"

#include "Lua/LuaDebugger.h"
#include "Http/HttpOriginPolicy.h"
#include "Http/HttpServer.h"
#include "Http/HttpStaticContent.h"
#include "Http/HttpUploadStore.h"
#include "Http/HttpValidators.h"

#include "Http/XrtNetwork.h"

#include "Basic/Application.h"
#include "Basic/Content.h"
#include "Basic/Director.h"
#include "Basic/Scheduler.h"
#include "Common/Async.h"
#include "Event/Event.h"
#include "Event/Listener.h"
#include "Support/Dictionary.h"
#include "Support/Value.h"
#include "Test/Test.h"

#include "rapidjson/stringbuffer.h"
#include "rapidjson/writer.h"

#include "yuescript/parser.hpp"

#include "zlib.h"

#if BX_PLATFORM_LINUX
#include <limits.h>
#include <unistd.h>

#include "ghc/fs_fwd.hpp"
namespace fs = ghc::filesystem;
#elif BX_PLATFORM_WINDOWS
#include "ghc/fs_fwd.hpp"
namespace fs = ghc::filesystem;
#else
#include <filesystem>
namespace fs = std::filesystem;
#endif // BX_PLATFORM_LINUX

#include <algorithm>
#include <array>
#include <atomic>
#include <charconv>
#include <chrono>
#include <condition_variable>
#include <cstdlib>
#include <limits>
#include <memory>
#include <mutex>
#include <optional>
#include <set>
#include <string_view>
#include <unordered_map>
#include <vector>

#include "SDL.h"

#if BX_PLATFORM_WINDOWS
#include <winsock2.h>
#include <ws2tcpip.h>

static std::string get_local_ip() {
	std::string localIP;

	char hostname[255] = {0};
	gethostname(hostname, sizeof(hostname));
	hostent* host = gethostbyname(hostname);
	if (host == nullptr) return localIP;

	short i = 0;
	while (host->h_addr_list[i]) {
		in_addr addr;
		memcpy(&addr, host->h_addr_list[i], sizeof(in_addr));
		Slice ip(inet_ntoa(addr));
		if (ip.left(8) == "192.168."_slice) { // C
			localIP = ip.toString();
			break;
		} else if (ip.left(3) == "10."_slice) { // A
			localIP = ip.toString();
		}
		i++;
	}
	return localIP;
}
#else // BX_PLATFORM_WINDOWS
#include <arpa/inet.h>
#include <ifaddrs.h>
#include <netinet/in.h>
#include <sys/socket.h>

static std::string get_local_ip() {
	std::string localIP;
	ifaddrs* ifAddrStruct = nullptr;
	ifaddrs* ifa = nullptr;
	void* tmpAddrPtr = nullptr;

	getifaddrs(&ifAddrStruct);

	for (ifa = ifAddrStruct; ifa != nullptr; ifa = ifa->ifa_next) {
		if (!ifa->ifa_addr) {
			continue;
		}
		if (ifa->ifa_addr->sa_family == AF_INET) {
			tmpAddrPtr = &(r_cast<sockaddr_in*>(ifa->ifa_addr))->sin_addr;
			char addressBuffer[INET_ADDRSTRLEN];
			inet_ntop(AF_INET, tmpAddrPtr, addressBuffer, INET_ADDRSTRLEN);

			Slice ip(addressBuffer);
			if (ip.left(8) == "192.168."_slice) { // C
				localIP = ip.toString();
				break;
			} else if (ip.left(3) == "10."_slice) { // A
				localIP = ip.toString();
			}
		}
	}
	if (ifAddrStruct != nullptr) freeifaddrs(ifAddrStruct);
	return localIP;
}
#endif // BX_PLATFORM_WINDOWS

NS_DORA_BEGIN

static std::string get_query_param(const std::string& resource, const std::string& key) {
	auto qpos = resource.find('?');
	if (qpos == std::string::npos) {
		return std::string{};
	}
	auto query = resource.substr(qpos + 1);
	size_t start = 0;
	while (start < query.size()) {
		auto amp = query.find('&', start);
		if (amp == std::string::npos) {
			amp = query.size();
		}
		auto part = query.substr(start, amp - start);
		auto eq = part.find('=');
		if (eq != std::string::npos) {
			auto name = part.substr(0, eq);
			if (name == key) {
				return part.substr(eq + 1);
			}
		}
		start = amp + 1;
	}
	return std::string{};
}

static std::string sha256_hex(std::string_view data) {
	if (data.empty()) {
		return {};
	}
	char hash[65];
	return DoraXrtSha256Hex(data.data(), data.size(), hash) ? std::string(hash) : std::string{};
}

static std::string hmac_sha256_hex(std::string_view key, std::string_view data) {
	char hash[65];
	return DoraXrtHmacSha256Hex(key.data(), key.size(), data.data(), data.size(), hash) ? std::string(hash) : std::string{};
}

static std::string canonicalize_query(std::vector<std::pair<std::string, std::string>> params) {
	if (params.empty()) return {};
	std::sort(params.begin(), params.end(), [](const auto& a, const auto& b) {
		if (a.first == b.first) {
			return a.second < b.second;
		}
		return a.first < b.first;
	});
	std::string query;
	for (size_t i = 0; i < params.size(); ++i) {
		if (i > 0) query += '&';
		auto encode = [](const std::string& text) {
			std::string result(text.size() * 3 + 1, '\0');
			size_t length = 0;
			if (!DoraXrtPercentEncode(text.data(), text.size(), result.data(), result.size(), &length, false)) return std::string{};
			result.resize(length);
			return result;
		};
		query += encode(params[i].first);
		query += '=';
		query += encode(params[i].second);
	}
	return query;
}

static std::string canonicalize_path(const std::string& path, const std::vector<std::pair<std::string, std::string>>& params) {
	if (params.empty()) return path;
	std::vector<std::pair<std::string, std::string>> pairs;
	pairs.reserve(params.size());
	for (const auto& param : params) {
		pairs.emplace_back(param.first, param.second);
	}
	auto query = canonicalize_query(std::move(pairs));
	return query.empty() ? path : path + "?"s + query;
}

static std::vector<std::pair<std::string, std::string>> parse_query_pairs(const std::string& resource) {
	std::vector<std::pair<std::string, std::string>> params;
	auto qpos = resource.find('?');
	if (qpos == std::string::npos) return params;
	auto query = resource.substr(qpos + 1);
	size_t start = 0;
	while (start < query.size()) {
		auto amp = query.find('&', start);
		if (amp == std::string::npos) {
			amp = query.size();
		}
		auto part = query.substr(start, amp - start);
		auto eq = part.find('=');
		if (eq != std::string::npos) {
			auto decode = [](const std::string& text) {
				std::string result(text.size() + 1, '\0');
				size_t length = 0;
				if (!DoraXrtPercentDecode(text.data(), text.size(), result.data(), result.size(), &length, true)) return std::string{};
				result.resize(length);
				return result;
			};
			auto name = decode(part.substr(0, eq));
			auto value = decode(part.substr(eq + 1));
			params.emplace_back(std::move(name), std::move(value));
		}
		start = amp + 1;
	}
	return params;
}

static Dictionary* makeAppWSMessage(String type, std::string&& msg = std::string{}) {
	auto payload = Dictionary::create();
	payload->set("type"_slice, Value::alloc(type.toString()));
	payload->set("msg"_slice, Value::alloc(msg));
	return payload;
}

// Build a DNS-independent set of names the server actually serves. Extra
// hostnames are opt-in (e.g. a configured mDNS name), never learned from Host.
static std::vector<std::string> web_ide_hosts() {
	std::vector<std::string> hosts{"localhost", "127.0.0.1", "::1"};
	auto add = [&](const char* address) {
		if (address) if (auto host = HttpPolicy::normalizeHost(address)) hosts.push_back(*host);
	};
#if BX_PLATFORM_WINDOWS
	char hostname[256]{};
	if (gethostname(hostname, sizeof(hostname)) == 0) {
		addrinfo hints{}, *addresses = nullptr;
		hints.ai_family = AF_UNSPEC;
		if (getaddrinfo(hostname, nullptr, &hints, &addresses) == 0) {
			for (auto p = addresses; p; p = p->ai_next) {
				char buffer[INET6_ADDRSTRLEN]{};
				if (p->ai_family == AF_INET) add(inet_ntop(AF_INET, &r_cast<sockaddr_in*>(p->ai_addr)->sin_addr, buffer, sizeof(buffer)));
				else if (p->ai_family == AF_INET6) add(inet_ntop(AF_INET6, &r_cast<sockaddr_in6*>(p->ai_addr)->sin6_addr, buffer, sizeof(buffer)));
			}
			freeaddrinfo(addresses);
		}
	}
#else
	ifaddrs* addresses = nullptr;
	if (getifaddrs(&addresses) == 0) {
		for (auto p = addresses; p; p = p->ifa_next) {
			if (!p->ifa_addr) continue;
			char buffer[INET6_ADDRSTRLEN]{};
			if (p->ifa_addr->sa_family == AF_INET) add(inet_ntop(AF_INET, &r_cast<sockaddr_in*>(p->ifa_addr)->sin_addr, buffer, sizeof(buffer)));
			else if (p->ifa_addr->sa_family == AF_INET6) add(inet_ntop(AF_INET6, &r_cast<sockaddr_in6*>(p->ifa_addr)->sin6_addr, buffer, sizeof(buffer)));
		}
		freeifaddrs(addresses);
	}
#endif
	if (const char* configured = std::getenv("DORA_WEB_IDE_HOSTS")) {
		std::string_view names(configured);
		while (!names.empty()) {
			auto comma = names.find(',');
			if (auto host = HttpPolicy::normalizeHost(names.substr(0, comma))) hosts.push_back(*host);
			if (comma == std::string_view::npos) break;
			names.remove_prefix(comma + 1);
		}
	}
	return hosts;
}

// The listener can start before DHCP completes. Refresh per worker so that
// loading a page with many assets does not enumerate interfaces per request.
static const std::vector<std::string>& current_web_ide_hosts() {
	using Clock = std::chrono::steady_clock;
	static thread_local std::vector<std::string> hosts;
	static thread_local Clock::time_point refresh;
	const auto now = Clock::now();
	if (hosts.empty() || now >= refresh) {
		hosts = web_ide_hosts();
		refresh = now + std::chrono::seconds(1);
	}
	return hosts;
}

static HttpPolicy::Access web_request_access(const DoraXrtHttpHeaderView* headers, size_t count,
	unsigned listenerPort, unsigned pagePort, const std::vector<std::string>& hosts, bool loopbackPeer = false) {
	std::string_view host;
	std::optional<std::string_view> origin;
	std::string_view fetchSite;
	unsigned hostCount = 0, originCount = 0, fetchSiteCount = 0;
	for (size_t i = 0; i < count; ++i) {
		auto name = HttpPolicy::lowerAscii(headers[i].name);
		if (name == "host") { host = headers[i].value; ++hostCount; }
		else if (name == "origin") { origin = headers[i].value; ++originCount; }
		else if (name == "sec-fetch-site") { fetchSite = headers[i].value; ++fetchSiteCount; }
	}
	return hostCount == 1 && originCount <= 1 && fetchSiteCount <= 1
		? HttpPolicy::access(host, origin, listenerPort, pagePort, hosts, loopbackPeer, fetchSite) : HttpPolicy::Access::Denied;
}

class WebSocketServer {
	struct Connection {
		explicit Connection(DoraXrtWebSocketConnection* ws)
			: webSocket(ws) { }
		DoraXrtWebSocketConnection* webSocket = nullptr;
		std::mutex lock;
	};
	using ConnectionPtr = std::shared_ptr<Connection>;
	using ConnectionMap = std::unordered_map<DoraXrtWebSocketConnection*, ConnectionPtr>;

public:
	explicit WebSocketServer(HttpServer* owner)
		: _owner(owner) { }

	~WebSocketServer() {
		stop();
	}

	int getConnectionCount() const {
		std::lock_guard<std::mutex> guard(_connectionLock);
		return s_cast<int>(_connections.size());
	}

	bool init() {
		return true;
	}

	void send(const std::string& msg) {
		auto connections = snapshotConnections();
		for (const auto& connection : connections) {
			if (!connection) continue;
			std::lock_guard<std::mutex> guard(connection->lock);
			if (connection->webSocket && DoraXrtWebSocketConnectionIsOpen(connection->webSocket)) {
				if (!DoraXrtWebSocketConnectionSendBinary(connection->webSocket, msg.data(), msg.size())) {
					Error("failed to send message to websocket connection!");
				}
			}
		}
	}

	void sendLog(const std::string& log) {
		rapidjson::StringBuffer buf;
		rapidjson::Writer<rapidjson::StringBuffer> writer(buf);
		writer.StartObject();
		writer.Key("name");
		writer.String("Log");
		writer.Key("text");
		writer.String(log.c_str(), log.size());
		writer.EndObject();
		Event::send("AppWS"sv, makeAppWSMessage("Send"_slice, std::string{buf.GetString(), buf.GetLength()}));
	}

	bool start(int port) {
		_port = port;
		DoraXrtWebSocketServerEvents events{};
		events.onAuthorize = [](void* owner, DoraXrtWebSocketConnection* connection, const char* target, const DoraXrtHttpHeaderView* headers, size_t count) -> int {
			auto self = r_cast<WebSocketServer*>(owner);
			if (!self->_owner) return 403;
			auto access = web_request_access(headers, count, self->_port, self->_owner->_httpPort, current_web_ide_hosts(), DoraXrtWebSocketIsLoopback(connection));
			if (access == HttpPolicy::Access::Denied) return 403;
			if (access == HttpPolicy::Access::Local) return 0;
			return self->_owner->isWebSocketAuthorized(target ? target : "/"s) ? 0 : 401;
		};
		events.onOpen = [](void* owner, DoraXrtWebSocketConnection* ws) {
			auto self = r_cast<WebSocketServer*>(owner);
			auto connection = std::make_shared<Connection>(ws);
			{
				std::lock_guard<std::mutex> guard(self->_connectionLock);
				self->_connections.emplace(ws, std::move(connection));
			}
			SharedApplication.invokeInLogic([]() {
				Event::send("AppWS"sv, makeAppWSMessage("Open"_slice));
			});
		};
		auto receive = [](void*, DoraXrtWebSocketConnection*, const void* data, size_t length) {
			auto message = std::make_shared<std::string>(r_cast<const char*>(data), length);
			SharedApplication.invokeInLogic([message = std::move(message)]() {
				Event::send("AppWS"sv, makeAppWSMessage("Receive"_slice, std::move(*message)));
			});
		};
		events.onBinary = receive;
		events.onText = [](void*, DoraXrtWebSocketConnection*, const void* data, size_t length) {
			auto message = std::make_shared<std::string>(r_cast<const char*>(data), length);
			SharedApplication.invokeInLogic([message = std::move(message)]() {
				Event::send("AppWS"sv, makeAppWSMessage("Receive"_slice, std::move(*message)));
			});
		};
		events.onClose = [](void* owner, DoraXrtWebSocketConnection* ws, int) {
			auto self = r_cast<WebSocketServer*>(owner);
			ConnectionPtr connection;
			{
				std::lock_guard<std::mutex> guard(self->_connectionLock);
				auto it = self->_connections.find(ws);
				if (it != self->_connections.end()) {
					connection = std::move(it->second);
					self->_connections.erase(it);
				}
			}
			if (connection) {
				std::lock_guard<std::mutex> guard(connection->lock);
				connection->webSocket = nullptr;
			}
			SharedApplication.invokeInLogic([]() {
				Event::send("AppWS"sv, makeAppWSMessage("Close"_slice));
			});
		};
		events.onError = [](void*, int error) {
			Error("websocket server error: {}", error);
		};
		_server = DoraXrtWebSocketServerCreate(port, 16u * 1024u * 1024u, &events, this);
		if (!_server) {
			Error("failed to bind websocket server port {}!", port);
			return false;
		}
		LogHandler += std::make_pair(this, &WebSocketServer::sendLog);
		return true;
	}

	void stop() {
		if (_server) {
			auto connections = snapshotConnections();
			for (const auto& connection : connections) {
				if (!connection) continue;
				std::lock_guard<std::mutex> guard(connection->lock);
				if (connection->webSocket && DoraXrtWebSocketConnectionIsOpen(connection->webSocket)) {
					DoraXrtWebSocketConnectionClose(connection->webSocket, DORA_XRT_WEBSOCKET_CLOSE_GOING_AWAY, "shutting down");
				}
			}
			DoraXrtWebSocketServerDestroy(_server);
			_server = nullptr;
		}
		LogHandler -= std::make_pair(this, &WebSocketServer::sendLog);
	}

private:
	std::vector<ConnectionPtr> snapshotConnections() const {
		std::vector<ConnectionPtr> connections;
		std::lock_guard<std::mutex> guard(_connectionLock);
		connections.reserve(_connections.size());
		for (const auto& [_, connection] : _connections) {
			connections.push_back(connection);
		}
		return connections;
	}

private:
	int _port = 0;
	HttpServer* _owner;
	DoraXrtWebSocketServer* _server = nullptr;
	ConnectionMap _connections;
	mutable std::mutex _connectionLock;
};

HttpServer::Response::Response(HttpServer::Response&& res)
	: content(std::move(res.content))
	, contentType(std::move(res.contentType))
	, status(res.status) { }

void HttpServer::Response::operator=(HttpServer::Response&& res) {
	content = std::move(res.content);
	contentType = std::move(res.contentType);
	status = res.status;
}

static std::optional<Slice> find_header(const HttpServer::Request& req, String name) {
	auto expected = name.toString();
	for (size_t i = 0; i + 1 < req.headers.size(); i += 2) {
		auto actual = req.headers[i].toString();
		if (actual.size() == expected.size() && std::equal(actual.begin(), actual.end(), expected.begin(), [](char a, char b) {
			return std::tolower(s_cast<unsigned char>(a)) == std::tolower(s_cast<unsigned char>(b));
		})) return req.headers[i + 1];
	}
	return std::nullopt;
}

static bool starts_with_ignore_ascii_case(std::string_view value, std::string_view prefix) {
	if (value.size() < prefix.size()) return false;
	return std::equal(prefix.begin(), prefix.end(), value.begin(), [](char a, char b) {
		return std::tolower(s_cast<unsigned char>(a)) == std::tolower(s_cast<unsigned char>(b));
	});
}

static std::string auth_body_hash(const HttpServer::Request& req) {
	auto contentType = req.contentType.toString();
	if (contentType.empty()) {
		if (auto value = find_header(req, "Content-Type"_slice)) contentType = value->toString();
	}
	if (starts_with_ignore_ascii_case(contentType, "multipart/form-data"sv)) {
		// Browsers generate multipart boundaries while sending the request, so the
		// Web IDE intentionally signs multipart uploads with an empty body hash.
		return {};
	}
	return sha256_hex(req.body.toString());
}

static bool constant_time_equal(std::string_view left, std::string_view right) {
	if (left.size() != right.size()) return false;
	unsigned char diff = 0;
	for (size_t i = 0; i < left.size(); i++) {
		diff |= static_cast<unsigned char>(left[i]) ^ static_cast<unsigned char>(right[i]);
	}
	return diff == 0;
}

static bool has_valid_auth(const HttpServer::Request& req, const std::string& token) {
	if (auto value = find_header(req, "X-Dora-Auth"_slice); value && constant_time_equal(value->toString(), token)) {
		return true;
	}
	if (auto value = find_header(req, "Authorization"_slice)) {
		const auto auth = value->toString();
		if (constant_time_equal(auth, token)) {
			return true;
		}
		const std::string bearer = "Bearer "s;
		if (auth.rfind(bearer, 0) == 0 && constant_time_equal(std::string_view(auth).substr(bearer.size()), token)) {
			return true;
		}
		const std::string dora = "Dora "s;
		if (auth.rfind(dora, 0) == 0 && constant_time_equal(std::string_view(auth).substr(dora.size()), token)) {
			return true;
		}
	}
	for (size_t i = 0; i + 1 < req.params.size(); i += 2) {
		if (req.params[i] == "auth"_slice && constant_time_equal(req.params[i + 1].toString(), token)) {
			return true;
		}
	}
	return false;
}

static void set_response(DoraXrtHttpServerResponse* response, int status, const std::string& content, const std::string& contentType) {
	DoraXrtHttpServerResponseSetStatus(response, s_cast<unsigned int>(status), nullptr);
	if (!contentType.empty()) DoraXrtHttpServerResponseSetHeader(response, "Content-Type", contentType.c_str());
	DoraXrtHttpServerResponseSetBodyCopy(response, content.data(), content.size(), nullptr);
}

static void set_unauthorized(DoraXrtHttpServerResponse* response) {
	set_response(response, 401, R"({"success":false,"message":"unauthorized"})"s, "application/json"s);
}

// A 304 has no body, but any Content-Length must describe the selected 200
// representation. Set it explicitly so XRT does not infer zero from the body.
static void set_not_modified(DoraXrtHttpServerResponse* response, size_t representationSize) {
	auto length = std::to_string(representationSize);
	DoraXrtHttpServerResponseSetHeader(response, "Content-Length", length.c_str());
	set_response(response, 304, {}, {});
}

static void set_service_unavailable(DoraXrtHttpServerResponse* response) {
	set_response(response, 503, R"({"success":false,"message":"server shutting down"})"s, "application/json"s);
}

static void set_logic_busy(DoraXrtHttpServerResponse* response) {
	DoraXrtHttpServerResponseSetHeader(response, "Retry-After", "2");
	set_response(response, 503, R"({"success":false,"message":"engine logic thread did not respond in time"})"s, "application/json"s);
}

// Bound time without a logic-thread heartbeat, not the total duration of a
// scheduled operation (compilation and Git commands can legitimately take longer).
constexpr double LogicDispatchTimeoutSeconds = 10.0;

template <class T>
class PendingLogicResult {
public:
	bool isCancelled() const noexcept {
		return _cancelled.load(std::memory_order_acquire);
	}

	void complete(T result) {
		if (isCancelled()) return;
		_result.emplace(std::move(result));
		_ready.post();
	}

	std::optional<T> wait(const std::atomic_bool& stopping, const std::atomic_uint64_t& generation, uint64_t requestGeneration, double timeoutSeconds = LogicDispatchTimeoutSeconds) {
		auto deadline = std::chrono::steady_clock::now() + std::chrono::duration_cast<std::chrono::steady_clock::duration>(std::chrono::duration<double>(timeoutSeconds));
		struct Heartbeat {
			std::atomic_bool queued{false};
			std::atomic_bool responded{false};
		};
		auto heartbeat = std::make_shared<Heartbeat>();
		while (!_ready.wait(50)) {
			if (stopping.load(std::memory_order_acquire)
				|| generation.load(std::memory_order_acquire) != requestGeneration
				|| !SharedApplication.isLogicRunning()) {
				_cancelled.store(true, std::memory_order_release);
				return std::nullopt;
			}
			if (heartbeat->responded.exchange(false, std::memory_order_acq_rel)) {
				deadline = std::chrono::steady_clock::now() + std::chrono::duration_cast<std::chrono::steady_clock::duration>(std::chrono::duration<double>(timeoutSeconds));
			}
			// At most one outstanding probe per request, even if the logic loop is stuck.
			if (!heartbeat->queued.exchange(true, std::memory_order_acq_rel)) {
				SharedApplication.invokeInLogic([heartbeat]() {
					heartbeat->responded.store(true, std::memory_order_release);
					heartbeat->queued.store(false, std::memory_order_release);
				});
			}
			if (timeoutSeconds > 0.0 && std::chrono::steady_clock::now() >= deadline) {
				_timedOut.store(true, std::memory_order_release);
				_cancelled.store(true, std::memory_order_release);
				return std::nullopt;
			}
		}
		return std::move(_result);
	}

	bool timedOut() const noexcept {
		return _timedOut.load(std::memory_order_acquire);
	}

private:
	std::atomic_bool _cancelled{false};
	std::atomic_bool _timedOut{false};
	bx::Semaphore _ready;
	std::optional<T> _result;
};

HttpServer::HttpServer()
	: _authTokenHasExpiry(false)
	, _staticCacheControl("no-cache") { }

HttpServer::~HttpServer() {
	stop();
}

int HttpServer::getWSConnectionCount() const noexcept {
	if (_webSocketServer) {
		return _webSocketServer->getConnectionCount();
	}
	return 0;
}

std::string HttpServer::getLocalIP() const noexcept {
	return get_local_ip();
}

void HttpServer::setWWWPath(String var) {
	_wwwPath = var.toString();
}

const std::string& HttpServer::getWWWPath() const noexcept {
	return _wwwPath;
}

static bool isValidHeaderValue(String value) {
	const auto text = value.toString();
	return text.find('\r') == std::string::npos && text.find('\n') == std::string::npos;
}

bool HttpServer::setStaticCacheControl(String cacheControl) {
	if (!isValidHeaderValue(cacheControl)) return false;
	std::lock_guard<std::mutex> lock(_staticCacheControlMutex);
	_staticCacheControl = cacheControl.toString();
	return true;
}

bool HttpServer::addStaticCacheControl(String pattern, String cacheControl) {
	if (!isValidHeaderValue(cacheControl)) return false;
	try {
		StaticCacheControlRule rule{
			std::regex(pattern.toString(), std::regex::ECMAScript),
			cacheControl.toString(),
		};
		std::lock_guard<std::mutex> lock(_staticCacheControlMutex);
		_staticCacheControlRules.push_back(std::move(rule));
		return true;
	} catch (const std::regex_error&) {
		return false;
	}
}

void HttpServer::clearStaticCacheControls() {
	std::lock_guard<std::mutex> lock(_staticCacheControlMutex);
	_staticCacheControlRules.clear();
}

std::string HttpServer::getStaticCacheControl(String requestPath) {
	const auto path = requestPath.toString();
	std::lock_guard<std::mutex> lock(_staticCacheControlMutex);
	for (const auto& rule : _staticCacheControlRules) {
		if (std::regex_match(path, rule.pattern)) {
			return rule.cacheControl;
		}
	}
	return _staticCacheControl;
}

void HttpServer::setAuthToken(String var) {
	std::lock_guard<std::mutex> lock(_authMutex);
	_authToken = var.toString();
	_authSessionId.clear();
	_authSessionSecret.clear();
	_authNonces.clear();
	if (_authToken.empty()) {
		_authTokenHasExpiry = false;
	} else {
		auto pos = _authToken.find(':');
		if (pos != std::string::npos) {
			_authSessionId = _authToken.substr(0, pos);
			_authSessionSecret = _authToken.substr(pos + 1);
		} else {
			_authSessionSecret = _authToken;
		}
		_authTokenHasExpiry = true;
		_authTokenExpiry = std::chrono::steady_clock::now() + std::chrono::seconds(AuthTokenTTLSeconds);
	}
}

const std::string& HttpServer::getAuthToken() const noexcept {
	return _authToken;
}

bool HttpServer::isAuthorized(const Request& req, std::string* staticToken) {
	std::lock_guard<std::mutex> lock(_authMutex);
	if (_authToken.empty()) {
		return false;
	}
	if (_authTokenHasExpiry && std::chrono::steady_clock::now() > _authTokenExpiry) {
		_authToken.clear();
		_authSessionId.clear();
		_authSessionSecret.clear();
		_authTokenHasExpiry = false;
		return false;
	}
	if (!_authSessionId.empty()) {
		auto sessionHeader = find_header(req, "X-Dora-Session"_slice);
		auto timestampHeader = find_header(req, "X-Dora-Timestamp"_slice);
		auto nonceHeader = find_header(req, "X-Dora-Nonce"_slice);
		auto signatureHeader = find_header(req, "X-Dora-Signature"_slice);
		if (!sessionHeader || !timestampHeader || !nonceHeader || !signatureHeader) {
			return false;
		}
		auto sessionId = sessionHeader->toString();
		if (sessionId != _authSessionId) {
			return false;
		}
		long long timestamp = 0;
		try {
			timestamp = std::stoll(timestampHeader->toString());
		} catch (...) {
			return false;
		}
		auto now = std::chrono::system_clock::now();
		auto nowSeconds = std::chrono::duration_cast<std::chrono::seconds>(now.time_since_epoch()).count();
		if (std::llabs(nowSeconds - timestamp) > AuthSignatureTTLSeconds) {
			return false;
		}
		auto nonce = nonceHeader->toString();
		std::vector<std::pair<std::string, std::string>> params;
		for (size_t i = 0; i + 1 < req.params.size(); i += 2) params.emplace_back(req.params[i].toString(), req.params[i + 1].toString());
		auto path = canonicalize_path(req.path.toString(), params);
		auto bodyHash = auth_body_hash(req);
		auto payload = fmt::format("{}\n{}\n{}\n{}\n{}\n{}", sessionId, req.method.toString(), path, timestampHeader->toString(), nonce, bodyHash);
		auto expected = hmac_sha256_hex(_authSessionSecret, payload);
		if (!constant_time_equal(expected, signatureHeader->toString())) {
			return false;
		}
		if (!rememberAuthNonce(nonce)) return false;
	} else if (!has_valid_auth(req, _authToken)) {
		return false;
	}
	if (_authTokenHasExpiry) {
		_authTokenExpiry = std::chrono::steady_clock::now() + std::chrono::seconds(AuthTokenTTLSeconds);
	}
	if (staticToken) *staticToken = makeStaticToken(req);
	return true;
}

bool HttpServer::rememberAuthNonce(const std::string& nonce) {
	const auto now = std::chrono::steady_clock::now();
	const auto cutoff = now - std::chrono::seconds(AuthSignatureTTLSeconds);
	for (auto it = _authNonces.begin(); it != _authNonces.end();) {
		if (it->second < cutoff) {
			it = _authNonces.erase(it);
		} else {
			++it;
		}
	}
	return _authNonces.emplace(nonce, now).second;
}

bool HttpServer::isWebSocketAuthorized(const std::string& resource) {
	std::lock_guard<std::mutex> lock(_authMutex);
	if (_authToken.empty()) {
		return false;
	}
	if (_authTokenHasExpiry && std::chrono::steady_clock::now() > _authTokenExpiry) {
		_authToken.clear();
		_authSessionId.clear();
		_authSessionSecret.clear();
		_authTokenHasExpiry = false;
		return false;
	}
	if (_authSessionId.empty()) {
		auto token = get_query_param(resource, "auth"s);
		if (!constant_time_equal(token, _authToken)) return false;
		if (_authTokenHasExpiry) {
			_authTokenExpiry = std::chrono::steady_clock::now() + std::chrono::seconds(AuthTokenTTLSeconds);
		}
		return true;
	}
	auto params = parse_query_pairs(resource);
	std::string sessionId;
	std::string timestamp;
	std::string nonce;
	std::string signature;
	std::vector<std::pair<std::string, std::string>> signParams;
	signParams.reserve(params.size());
	for (const auto& param : params) {
		if (param.first == "session"s) {
			sessionId = param.second;
		} else if (param.first == "ts"s) {
			timestamp = param.second;
		} else if (param.first == "nonce"s) {
			nonce = param.second;
		} else if (param.first == "sig"s) {
			signature = param.second;
		} else {
			signParams.push_back(param);
		}
	}
	if (sessionId.empty() || timestamp.empty() || nonce.empty() || signature.empty()) {
		return false;
	}
	if (sessionId != _authSessionId) {
		return false;
	}
	long long tsValue = 0;
	try {
		tsValue = std::stoll(timestamp);
	} catch (...) {
		return false;
	}
	auto now = std::chrono::system_clock::now();
	auto nowSeconds = std::chrono::duration_cast<std::chrono::seconds>(now.time_since_epoch()).count();
	if (std::llabs(nowSeconds - tsValue) > AuthSignatureTTLSeconds) {
		return false;
	}
	auto pathEnd = resource.find('?');
	auto path = pathEnd == std::string::npos ? resource : resource.substr(0, pathEnd);
	signParams.emplace_back("nonce"s, nonce);
	signParams.emplace_back("session"s, sessionId);
	signParams.emplace_back("ts"s, timestamp);
	auto canonicalPath = canonicalize_query(signParams);
	if (!canonicalPath.empty()) {
		canonicalPath = path + "?"s + canonicalPath;
	} else {
		canonicalPath = path;
	}
	auto payload = fmt::format("{}\nGET\n{}\n{}\n{}\n{}", sessionId, canonicalPath, timestamp, nonce, ""s);
	auto expected = hmac_sha256_hex(_authSessionSecret, payload);
	if (!constant_time_equal(expected, signature)) {
		return false;
	}
	if (!rememberAuthNonce(nonce)) return false;
	if (_authTokenHasExpiry) {
		_authTokenExpiry = std::chrono::steady_clock::now() + std::chrono::seconds(AuthTokenTTLSeconds);
	}
	return true;
}

void HttpServer::post(String pattern, const ServiceHandler& handler) {
	_posts.push_back({pattern.toString(), handler});
}

void HttpServer::get(String pattern, const ServiceHandler& handler) {
	_gets.push_back({pattern.toString(), handler});
}

void HttpServer::postSchedule(String pattern, const PostScheduledHandler& handler) {
	_postScheduled.push_back({pattern.toString(), handler});
}

void HttpServer::upload(String pattern, const FileAcceptHandler& acceptHandler, const FileDoneHandler& doneHandler) {
	_files.push_back({pattern.toString(), acceptHandler, doneHandler});
}

static bool route_matches(const std::string& pattern, const std::string& path) {
	try {
		return std::regex_match(path, std::regex(pattern, std::regex::ECMAScript));
	} catch (const std::regex_error&) {
		return pattern == path;
	}
}

static HttpServer::Request make_request(const DoraXrtHttpServerRequest* nativeRequest, HttpPolicy::Access access) {
	HttpServer::Request request;
	request.localAccess = access == HttpPolicy::Access::Local;
	// A timeout may return while a handler is still executing. Every Slice must
	// therefore own backing data through copies of Request, including query data.
	auto params = parse_query_pairs(nativeRequest->target);
	auto storage = std::make_shared<std::vector<std::string>>();
	storage->reserve(4u + nativeRequest->headerCount * 2u + params.size() * 2u);
	request.storage = storage;
	auto copy = [&](const char* text) -> Slice {
		storage->emplace_back(text ? text : "");
		return storage->back();
	};
	request.method = copy(nativeRequest->methodText);
	request.path = copy(nativeRequest->path);
	request.headers.reserve(nativeRequest->headerCount * 2u);
	for (size_t i = 0; i < nativeRequest->headerCount; ++i) {
		request.headers.emplace_back(copy(nativeRequest->headers[i].name));
		request.headers.emplace_back(copy(nativeRequest->headers[i].value));
	}
	request.params.reserve(params.size() * 2u);
	for (auto& [name, value] : params) {
		storage->push_back(std::move(name));
		request.params.emplace_back(storage->back());
		storage->push_back(std::move(value));
		request.params.emplace_back(storage->back());
	}
	request.contentType = copy(DoraXrtHttpServerRequestHeader(nativeRequest, "Content-Type"));
	storage->emplace_back(nativeRequest->body ? r_cast<const char*>(nativeRequest->body) : "", nativeRequest->body ? nativeRequest->bodyLen : 0u);
	request.body = storage->back();
	return request;
}

static bool valid_static_path(const std::string& path) {
	if (path.empty() || path.front() != '/' || path.find('\0') != std::string::npos || path.find('\\') != std::string::npos) return false;
	size_t start = 1;
	while (start <= path.size()) {
		auto end = path.find('/', start);
		if (end == std::string::npos) end = path.size();
		auto part = std::string_view(path).substr(start, end - start);
		if (part == ".."sv) return false;
		start = end + 1;
	}
	return true;
}

static const char* content_type_for_path(const std::string& path) {
	auto dot = path.find_last_of('.');
	auto ext = dot == std::string::npos ? std::string{} : path.substr(dot);
	std::transform(ext.begin(), ext.end(), ext.begin(), [](unsigned char ch) { return s_cast<char>(std::tolower(ch)); });
	static const std::unordered_map<std::string, const char*> types{
		{".html", "text/html; charset=utf-8"}, {".htm", "text/html; charset=utf-8"},
		{".js", "text/javascript; charset=utf-8"}, {".mjs", "text/javascript; charset=utf-8"},
		{".css", "text/css; charset=utf-8"}, {".json", "application/json; charset=utf-8"},
		{".txt", "text/plain; charset=utf-8"}, {".xml", "application/xml; charset=utf-8"},
		{".svg", "image/svg+xml"}, {".png", "image/png"}, {".jpg", "image/jpeg"}, {".jpeg", "image/jpeg"},
		{".gif", "image/gif"}, {".webp", "image/webp"}, {".ico", "image/x-icon"},
		{".wasm", "application/wasm"}, {".pdf", "application/pdf"}, {".zip", "application/zip"},
		{".woff", "font/woff"}, {".woff2", "font/woff2"}, {".ttf", "font/ttf"}, {".otf", "font/otf"},
		{".mp3", "audio/mpeg"}, {".ogg", "audio/ogg"}, {".wav", "audio/wav"}, {".mp4", "video/mp4"},
	};
	auto it = types.find(ext);
	return it == types.end() ? "application/octet-stream" : it->second;
}

static bool is_compressible_content_type(std::string_view contentType) {
	auto separator = contentType.find(';');
	auto mimeType = contentType.substr(0, separator);
	if (mimeType.rfind("text/", 0) == 0) return mimeType != "text/event-stream"sv;
	return mimeType == "image/svg+xml"sv
		|| mimeType == "application/javascript"sv
		|| mimeType == "application/x-javascript"sv
		|| mimeType == "application/json"sv
		|| mimeType == "application/ld+json"sv
		|| mimeType == "application/xml"sv
		|| mimeType == "application/xhtml+xml"sv
		|| mimeType == "application/rss+xml"sv
		|| mimeType == "application/atom+xml"sv
		|| mimeType == "application/xslt+xml"sv
		|| mimeType == "application/protobuf"sv
		|| mimeType == "application/wasm"sv;
}

static std::string_view trim_http_token(std::string_view value) {
	while (!value.empty() && (value.front() == ' ' || value.front() == '\t')) value.remove_prefix(1);
	while (!value.empty() && (value.back() == ' ' || value.back() == '\t')) value.remove_suffix(1);
	return value;
}

static constexpr auto StaticSessionCookie = "DoraStaticSession="sv;

std::string HttpServer::makeStaticToken(const Request& req) const {
	auto host = find_header(req, "Host"_slice);
	if (!host) return {};
	// Bind the credential to this HTTP authority and keep it separate from
	// the signatures accepted by the HTTP API and WebSocket handshake.
	return hmac_sha256_hex(_authToken, "Dora static session\n"s + HttpPolicy::lowerAscii(host->toString()));
}

bool HttpServer::isStaticAuthorized(const Request& req) {
	auto cookie = find_header(req, "Cookie"_slice);
	if (!cookie) return false;
	auto origin = find_header(req, "Origin"_slice);
	auto fetchSite = find_header(req, "Sec-Fetch-Site"_slice);
	auto host = find_header(req, "Host"_slice);
	if ((fetchSite && *fetchSite != "same-origin"_slice)
		|| (origin && (!host || !HttpPolicy::sameHttpOrigin(host->toString(), origin->toString(), _httpPort)))) {
		return false;
	}
	const auto header = cookie->toString();
	auto pairs = std::string_view(header);
	while (!pairs.empty()) {
		auto separator = pairs.find(';');
		auto pair = trim_http_token(pairs.substr(0, separator));
		if (pair.starts_with(StaticSessionCookie)) {
			std::lock_guard<std::mutex> lock(_authMutex);
			if (_authToken.empty() || (_authTokenHasExpiry && std::chrono::steady_clock::now() > _authTokenExpiry)) return false;
			auto expected = makeStaticToken(req);
			return !expected.empty() && constant_time_equal(pair.substr(StaticSessionCookie.size()), expected);
		}
		if (separator == std::string_view::npos) break;
		pairs.remove_prefix(separator + 1);
	}
	return false;
}

static bool token_equals_ignore_case(std::string_view left, std::string_view right) {
	return left.size() == right.size() && std::equal(left.begin(), left.end(), right.begin(), [](char a, char b) {
		return std::tolower(s_cast<unsigned char>(a)) == std::tolower(s_cast<unsigned char>(b));
	});
}

static std::optional<double> content_coding_quality(std::string_view value) {
	double quality = 1.0;
	auto separator = value.find(';');
	while (separator != std::string_view::npos) {
		value.remove_prefix(separator + 1);
		separator = value.find(';');
		auto parameter = trim_http_token(value.substr(0, separator));
		auto equal = parameter.find('=');
		if (equal == std::string_view::npos || !token_equals_ignore_case(trim_http_token(parameter.substr(0, equal)), "q"sv)) continue;
		auto qualityText = trim_http_token(parameter.substr(equal + 1));
		if (qualityText.empty()) return std::nullopt;
		std::string text(qualityText);
		char* end = nullptr;
		quality = std::strtod(text.c_str(), &end);
		if (end != text.c_str() + text.size() || quality < 0.0 || quality > 1.0) return std::nullopt;
		break;
	}
	return quality;
}

static bool accepts_gzip_header(std::string_view value) {
	std::optional<double> gzipQuality;
	std::optional<double> wildcardQuality;
	while (!value.empty()) {
		auto comma = value.find(',');
		auto item = trim_http_token(value.substr(0, comma));
		auto separator = item.find(';');
		auto coding = trim_http_token(item.substr(0, separator));
		if (auto quality = content_coding_quality(item)) {
			if (token_equals_ignore_case(coding, "gzip"sv)) gzipQuality = *quality;
			else if (coding == "*"sv) wildcardQuality = *quality;
		}
		if (comma == std::string_view::npos) break;
		value.remove_prefix(comma + 1);
	}
	return gzipQuality.value_or(wildcardQuality.value_or(0.0)) > 0.0;
}

static bool accepts_gzip(const HttpServer::Request& request) {
	auto header = find_header(request, "Accept-Encoding"_slice);
	return header && accepts_gzip_header({header->rawData(), header->size()});
}

static std::optional<std::string> gzip_compress(std::string_view content) {
	z_stream stream{};
	if (deflateInit2(&stream, Z_DEFAULT_COMPRESSION, Z_DEFLATED, MAX_WBITS + 16, 8, Z_DEFAULT_STRATEGY) != Z_OK) return std::nullopt;
	std::string compressed;
	compressed.reserve(content.size() / 2);
	std::array<unsigned char, 64 * 1024> buffer{};
	size_t offset = 0;
	int result = Z_OK;
	while (result != Z_STREAM_END) {
		if (stream.avail_in == 0 && offset < content.size()) {
			auto length = std::min(content.size() - offset, s_cast<size_t>(std::numeric_limits<uInt>::max()));
			stream.next_in = r_cast<Bytef*>(const_cast<char*>(content.data() + offset));
			stream.avail_in = s_cast<uInt>(length);
			offset += length;
		}
		stream.next_out = buffer.data();
		stream.avail_out = s_cast<uInt>(buffer.size());
		result = deflate(&stream, offset == content.size() ? Z_FINISH : Z_NO_FLUSH);
		if (result != Z_OK && result != Z_STREAM_END) {
			deflateEnd(&stream);
			return std::nullopt;
		}
		compressed.append(r_cast<const char*>(buffer.data()), buffer.size() - stream.avail_out);
	}
	deflateEnd(&stream);
	return compressed;
}

using StaticContent = HttpPolicy::StaticContent;

struct StaticFile {
	std::string original;
	std::string precompressed;

	explicit operator bool() const { return !original.empty() || !precompressed.empty(); }
};

// Public requests only resolve files in the configured physical web root.
// Never use Content's implicit workspace, asset or project search paths here.
static StaticFile resolvePublicStaticFile(const std::string& directory, const std::string& relativePath) {
	if (directory.empty()) return {};
	auto relative = HttpUpload::fromUtf8(relativePath);
	if (relative.has_root_path()) return {};
	for (const auto& part : relative) {
		auto name = HttpUpload::utf8(part);
		if (name.starts_with('.') || name == "dora-ready") return {};
	}
	std::error_code error;
	auto directoryPath = HttpUpload::fromUtf8(directory);
	if (fs::is_symlink(directoryPath, error) || error) return {};
	auto root = fs::canonical(directoryPath, error);
	if (error) return {};
	auto resolve = [&](const fs::path& candidate) -> std::string {
		auto file = fs::canonical(root / candidate, error);
		if (error || !HttpUpload::contained(root, file) || !fs::is_regular_file(file, error) || error) return {};
		return HttpUpload::utf8(file);
	};
	return {resolve(relative), resolve(HttpUpload::fromUtf8(relativePath + ".gz"))};
}

// Resolve the original once so a companion cannot come from another Content
// search path. Content handles disk files, ZIP mounts and Android APK assets.
static StaticFile resolveStaticFile(const std::string& path) {
	auto file = SharedContent.exist(path) ? SharedContent.getFullPath(path) : ""s;
	auto companion = (file.empty() ? path : file) + ".gz";
	if (SharedContent.exist(companion)) companion = SharedContent.getFullPath(companion);
	else companion.clear();
	return {std::move(file), std::move(companion)};
}

static StaticContent loadStaticContent(const StaticFile& file, bool useGzip) {
	if (file.original.empty()) {
		auto packed = SharedContent.loadUnsafe(file.precompressed);
		if (useGzip && HttpPolicy::isPrecompressedGzip(packed)) return {std::move(packed), true};
		if (auto data = HttpPolicy::decodePrecompressedGzip(packed)) return {std::move(*data), false};
		return {};
	}
	auto data = SharedContent.loadUnsafe(file.original);
	if (!useGzip || data.empty()) return {std::move(data), false};
	if (!file.precompressed.empty()) {
		auto packed = SharedContent.loadUnsafe(file.precompressed);
		if (HttpPolicy::matchesPrecompressedGzip(data, packed)) return {std::move(packed), true};
	}
	// Custom/development assets need no build step. Retain the existing gzip
	// fallback, without keeping either representation alive between requests.
	if (auto packed = gzip_compress(data); packed && packed->size() < data.size())
		return {std::move(*packed), true};
	return {std::move(data), false};
}

constexpr size_t DynamicResponseCompressionThreshold = 1024;

struct DynamicResponseContent {
	HttpServer::Response response;
	bool varyAcceptEncoding = false;
	bool gzipEncoded = false;
};

static DynamicResponseContent prepare_dynamic_response(HttpServer::Response&& response, bool gzipAccepted) {
	DynamicResponseContent result{std::move(response)};
	result.varyAcceptEncoding = is_compressible_content_type(result.response.contentType);
	if (gzipAccepted && result.varyAcceptEncoding && result.response.content.size() >= DynamicResponseCompressionThreshold) {
		if (auto compressed = gzip_compress(result.response.content); compressed && compressed->size() < result.response.content.size()) {
			result.response.content = std::move(*compressed);
			result.gzipEncoded = true;
		}
	}
	return result;
}

#if DORA_TEST
#include "Native/HttpServer.inc"
#endif // DORA_TEST

enum class RangeParseResult {
	None,
	Valid,
	Unsatisfiable,
};

struct ByteRange {
	size_t first = 0;
	size_t last = 0;
};

static RangeParseResult parse_byte_range(const HttpServer::Request& request, size_t contentSize, ByteRange& result) {
	auto header = find_header(request, "Range"_slice);
	if (!header) return RangeParseResult::None;
	auto value = header->toString();
	if (value.rfind("bytes="s, 0) != 0) return RangeParseResult::None;
	auto range = std::string_view(value).substr(6);
	if (range.empty() || range.find(',') != std::string_view::npos || contentSize == 0) return RangeParseResult::Unsatisfiable;
	auto dash = range.find('-');
	if (dash == std::string_view::npos) return RangeParseResult::Unsatisfiable;
	auto firstText = range.substr(0, dash);
	auto lastText = range.substr(dash + 1);
	auto parse = [](std::string_view text, uint64_t& number) {
		if (text.empty()) return false;
		auto [ptr, error] = std::from_chars(text.data(), text.data() + text.size(), number);
		return error == std::errc{} && ptr == text.data() + text.size();
	};
	uint64_t first = 0;
	uint64_t last = 0;
	if (firstText.empty()) {
		uint64_t suffix = 0;
		if (!parse(lastText, suffix) || suffix == 0) return RangeParseResult::Unsatisfiable;
		result.first = suffix >= contentSize ? 0 : contentSize - s_cast<size_t>(suffix);
		result.last = contentSize - 1;
		return RangeParseResult::Valid;
	}
	if (!parse(firstText, first) || first >= contentSize) return RangeParseResult::Unsatisfiable;
	if (lastText.empty()) {
		last = contentSize - 1;
	} else if (!parse(lastText, last) || first > last) {
		return RangeParseResult::Unsatisfiable;
	}
	result.first = s_cast<size_t>(first);
	result.last = s_cast<size_t>(std::min<uint64_t>(last, contentSize - 1));
	return RangeParseResult::Valid;
}

bool HttpServer::start(int port) {
	if (_server) return false;
	_httpPort = port;
	DoraXrtHttpServerEvents events{};
	// Scheduled routes may wait for further HTTP requests (compiler startup,
	// polling and results). Keep that wait off XRT's network worker.
	events.shouldDefer = [](void* owner, const char* path) -> int {
		if (std::string_view(path).starts_with("/debug/")) return 1;
		auto self = r_cast<HttpServer*>(owner);
		for (const auto& route : self->_postScheduled) {
			if (route_matches(route.pattern, path)) return 1;
		}
		// Disk upload parsing/copying also runs off the shared network worker.
		if (std::string_view(path) == "/upload/resumable") return 1;
		for (const auto& route : self->_files) {
			if (route_matches(route.pattern, path)) return 1;
		}
		return 0;
	};
	events.temporaryDirectory = SharedContent.getWritablePath().c_str();
	events.onUploadHead = [](void* owner, const DoraXrtHttpServerRequest* nativeRequest) -> int {
		auto self = r_cast<HttpServer*>(owner);
		if (nativeRequest->method != DORA_XRT_HTTP_METHOD_POST) return 0;
		const auto path = std::string(nativeRequest->path);
		if (std::none_of(self->_files.begin(), self->_files.end(), [&](const auto& route) { return route_matches(route.pattern, path); })) return 0;
		auto contentType = DoraXrtHttpServerRequestHeader(nativeRequest, "Content-Type");
		if (!contentType || !starts_with_ignore_ascii_case(contentType, "multipart/form-data"sv)) return 400;
		auto access = web_request_access(nativeRequest->headers, nativeRequest->headerCount, self->_httpPort, self->_httpPort, current_web_ide_hosts(), nativeRequest->loopbackPeer);
		if (access == HttpPolicy::Access::Denied) return 403;
		auto request = make_request(nativeRequest, access);
		auto origin = find_header(request, "Origin"_slice);
		auto fetchSite = find_header(request, "Sec-Fetch-Site"_slice);
		if (HttpPolicy::needsAuthentication(access, false, origin.has_value(), fetchSite ? fetchSite->toString() : ""s, false)
			&& !self->isAuthorized(request)) return 401;
		return 1;
	};
	events.onRequest = [](void* owner, const DoraXrtHttpServerRequest* nativeRequest, DoraXrtHttpServerResponse* nativeResponse) -> int {
		auto self = r_cast<HttpServer*>(owner);
		const auto requestGeneration = self->_generation.load(std::memory_order_acquire);
		auto access = web_request_access(nativeRequest->headers, nativeRequest->headerCount, self->_httpPort, self->_httpPort, current_web_ide_hosts(), nativeRequest->loopbackPeer);
		if (access == HttpPolicy::Access::Denied) {
			set_response(nativeResponse, 403, R"({"success":false,"message":"request host or origin is not allowed"})"s, "application/json"s);
			return true;
		}
		auto request = make_request(nativeRequest, access);
		auto path = request.path.toString();
		const bool engineSettingsLocalOnly = path == "/engine-settings"sv
			|| path.starts_with("/engine-settings/"sv) || path == "/agent/storage/cleanup"sv;
		if (engineSettingsLocalOnly) {
			DoraXrtHttpServerResponseSetHeader(nativeResponse, "Cache-Control", "no-store");
			if (!request.localAccess) {
				set_response(nativeResponse, 403, R"({"success":false,"code":"LOCAL_ACCESS_REQUIRED","message":"engine settings require local same-origin access"})"s, "application/json"s);
				return true;
			}
		}
		if (path == "/native-game/sign" && !request.localAccess) {
			set_response(nativeResponse, 403, R"({"success":false,"message":"APK signing requires a loopback connection to Dora"})"s, "application/json"s);
			return true;
		}
		// Echo only the validated concrete Origin. Preflights contain no session;
		// the actual request must still authenticate before reaching a handler.
		auto origin = find_header(request, "Origin"_slice);
		auto fetchSite = find_header(request, "Sec-Fetch-Site"_slice);
		const bool readMethod = nativeRequest->method == DORA_XRT_HTTP_METHOD_GET || nativeRequest->method == DORA_XRT_HTTP_METHOD_HEAD;
		const bool staticRead = readMethod
			&& std::none_of(self->_gets.begin(), self->_gets.end(), [&](const auto& route) { return route_matches(route.pattern, path); });
		std::string requestPath;
		StaticFile publicFile;
		if (readMethod) {
			requestPath.resize(path.size() + 1);
			size_t decodedLength = 0;
			if (!DoraXrtPercentDecode(path.data(), path.size(), requestPath.data(), requestPath.size(), &decodedLength, false)) return false;
			requestPath.resize(decodedLength);
			if (!valid_static_path(requestPath)) return false;
			if (requestPath.back() == '/') requestPath += "index.html";
			if (staticRead) publicFile = resolvePublicStaticFile(self->_wwwPath, requestPath.substr(1));
		}
		const bool publicRead = static_cast<bool>(publicFile);
		auto fetchMode = find_header(request, "Sec-Fetch-Mode"_slice);
		auto fetchDest = find_header(request, "Sec-Fetch-Dest"_slice);
		const bool documentNavigation = fetchMode && fetchDest && *fetchMode == "navigate"_slice && *fetchDest == "document"_slice;
		// Module scripts use CORS mode even on the same LAN origin. They must
		// bootstrap the login UI before a session exists. This never exempts an
		// API route or a cross-origin static read from authentication.
		auto host = find_header(request, "Host"_slice);
		const bool sameOriginBootstrap = publicRead && origin && host && (!fetchSite || *fetchSite == "same-origin"_slice)
			&& HttpPolicy::sameHttpOrigin(host->toString(), origin->toString(), self->_httpPort);
		const bool authenticationRequired = HttpPolicy::needsAuthentication(access, publicRead,
			origin.has_value() && !sameOriginBootstrap, fetchSite ? fetchSite->toString() : ""s, documentNavigation);
		const bool privateStaticRead = staticRead && !publicRead;
		DoraXrtHttpServerResponseSetHeader(nativeResponse, "Vary", privateStaticRead
			? "Origin, Sec-Fetch-Site, Sec-Fetch-Mode, Sec-Fetch-Dest, Cookie"
			: "Origin, Sec-Fetch-Site, Sec-Fetch-Mode, Sec-Fetch-Dest");
		const bool staticSessionRequest = nativeRequest->method == DORA_XRT_HTTP_METHOD_POST && path == "/static-session"sv;
		if (authenticationRequired || privateStaticRead || staticSessionRequest || path == "/native-game/sign")
			DoraXrtHttpServerResponseSetHeader(nativeResponse, "Cache-Control", "no-store");
		if (origin) {
			auto value = origin->toString();
			DoraXrtHttpServerResponseSetHeader(nativeResponse, "Access-Control-Allow-Origin", value.c_str());
			DoraXrtHttpServerResponseSetHeader(nativeResponse, "Access-Control-Allow-Methods", "GET, HEAD, POST, OPTIONS");
			DoraXrtHttpServerResponseSetHeader(nativeResponse, "Access-Control-Allow-Headers", "Content-Type, Authorization, X-Dora-Auth, If-None-Match, Range, X-Dora-Session, X-Dora-Timestamp, X-Dora-Nonce, X-Dora-Signature");
			DoraXrtHttpServerResponseSetHeader(nativeResponse, "Access-Control-Expose-Headers", "ETag, Content-Range, Retry-After");
		}
		std::string staticToken;
		if (nativeRequest->method != DORA_XRT_HTTP_METHOD_OPTIONS
			&& path != "/auth"sv && path != "/auth/confirm"sv
			&& authenticationRequired
			&& !nativeRequest->uploadAuthorized
			&& !(staticRead && self->isStaticAuthorized(request))
			&& !self->isAuthorized(request, staticSessionRequest ? &staticToken : nullptr)) {
			set_unauthorized(nativeResponse);
			return true;
		}
		if (staticSessionRequest) {
			if (!staticToken.empty()) {
				const auto cookie = fmt::format("{}{}; Path=/; HttpOnly; SameSite=Strict", StaticSessionCookie, staticToken);
				DoraXrtHttpServerResponseSetHeader(nativeResponse, "Set-Cookie", cookie.c_str());
			}
			set_response(nativeResponse, 204, {}, {});
			return true;
		}
		const bool gzipAccepted = accepts_gzip(request);
		auto respond = [&](HttpServer::Response&& response) {
			auto prepared = prepare_dynamic_response(std::move(response), gzipAccepted);
			if (prepared.varyAcceptEncoding) DoraXrtHttpServerResponseSetHeader(nativeResponse, "Vary", "Origin, Sec-Fetch-Site, Sec-Fetch-Mode, Sec-Fetch-Dest, Accept-Encoding");
			if (prepared.gzipEncoded) DoraXrtHttpServerResponseSetHeader(nativeResponse, "Content-Encoding", "gzip");
			set_response(nativeResponse, prepared.response.status > 0 ? prepared.response.status : 200, prepared.response.content, prepared.response.contentType);
		};
		if (nativeRequest->method == DORA_XRT_HTTP_METHOD_OPTIONS) {
			set_response(nativeResponse, 200, {}, {});
			return true;
		}
		if (readMethod) {
			if (nativeRequest->method == DORA_XRT_HTTP_METHOD_GET) {
				for (const auto& route : self->_gets) {
					if (!route_matches(route.pattern, path)) continue;
					auto pending = std::make_shared<PendingLogicResult<HttpServer::Response>>();
					SharedApplication.invokeInLogic([pending, route = &route, request]() {
						if (!pending->isCancelled()) pending->complete(route->handler(request));
					});
					auto response = pending->wait(self->_stopping, self->_generation, requestGeneration);
					if (!response) {
						if (pending->timedOut()) set_logic_busy(nativeResponse); else set_service_unavailable(nativeResponse);
					} else respond(std::move(*response));
					return true;
				}
			}
			auto relativePath = requestPath.substr(1);
			auto file = std::move(publicFile);
			if (!file) {
				file = resolveStaticFile(relativePath);
				if (!file && !self->_wwwPath.empty()) file = resolveStaticFile(Path::concat({self->_wwwPath, relativePath}));
				if (!file) file = resolveStaticFile(Path::concat({SharedContent.getWritablePath(), relativePath}));
				if (!file) return false;
			}
			const auto* contentType = content_type_for_path(relativePath);
			const bool compressible = is_compressible_content_type(contentType) || file.original.empty();
			const bool useGzip = compressible && !find_header(request, "Range"_slice) && accepts_gzip(request);
			auto pending = std::make_shared<PendingLogicResult<StaticContent>>();
			SharedContent.getThread()->run([pending, file = std::move(file), useGzip]() {
				if (pending->isCancelled()) return;
				StaticContent result = loadStaticContent(file, useGzip);
				if (!pending->isCancelled()) pending->complete(std::move(result));
			});
			auto content = pending->wait(self->_stopping, self->_generation, requestGeneration);
			if (!content) {
				if (pending->timedOut()) set_logic_busy(nativeResponse); else set_service_unavailable(nativeResponse);
				return true;
			}
			if (content->data.empty()) return false;
			const auto etag = fmt::format("\"{:08x}-{}{}\"",
				crc32(0, r_cast<const Bytef*>(content->data.data()), s_cast<uInt>(content->data.size())),
				content->data.size(), content->gzipEncoded ? "-g"sv : ""sv);
			auto cacheControl = authenticationRequired || !publicRead ? "no-store"s : self->getStaticCacheControl(requestPath);
			DoraXrtHttpServerResponseSetHeader(nativeResponse, "Content-Type", contentType);
			if (compressible) DoraXrtHttpServerResponseSetHeader(nativeResponse, "Vary", privateStaticRead
				? "Origin, Sec-Fetch-Site, Sec-Fetch-Mode, Sec-Fetch-Dest, Cookie, Accept-Encoding"
				: "Origin, Sec-Fetch-Site, Sec-Fetch-Mode, Sec-Fetch-Dest, Accept-Encoding");
			if (content->gzipEncoded) DoraXrtHttpServerResponseSetHeader(nativeResponse, "Content-Encoding", "gzip");
			if (!cacheControl.empty()) DoraXrtHttpServerResponseSetHeader(nativeResponse, "Cache-Control", cacheControl.c_str());
			DoraXrtHttpServerResponseSetHeader(nativeResponse, "Accept-Ranges", "bytes");
			DoraXrtHttpServerResponseSetHeader(nativeResponse, "ETag", etag.c_str());
			if (auto ifNoneMatch = find_header(request, "If-None-Match"_slice)) {
				const auto matchValue = ifNoneMatch->toString();
				if (HttpPolicy::ifNoneMatch(matchValue, etag)) {
					set_not_modified(nativeResponse, content->data.size());
					return true;
				}
			}
			ByteRange range;
			auto rangeResult = parse_byte_range(request, content->data.size(), range);
			if (rangeResult == RangeParseResult::Unsatisfiable) {
				auto contentRange = fmt::format("bytes */{}", content->data.size());
				DoraXrtHttpServerResponseSetHeader(nativeResponse, "Content-Range", contentRange.c_str());
				set_response(nativeResponse, 416, {}, {});
				return true;
			}
			auto first = rangeResult == RangeParseResult::Valid ? range.first : 0;
			auto last = rangeResult == RangeParseResult::Valid ? range.last : content->data.size() - 1;
			auto length = last - first + 1;
			if (rangeResult == RangeParseResult::Valid) {
				auto contentRange = fmt::format("bytes {}-{}/{}", first, last, content->data.size());
				DoraXrtHttpServerResponseSetHeader(nativeResponse, "Content-Range", contentRange.c_str());
			}
			DoraXrtHttpServerResponseSetStatus(nativeResponse, rangeResult == RangeParseResult::Valid ? 206u : 200u, nullptr);
			if (nativeRequest->method == DORA_XRT_HTTP_METHOD_HEAD) {
				auto contentLength = std::to_string(length);
				DoraXrtHttpServerResponseSetHeader(nativeResponse, "Content-Length", contentLength.c_str());
			} else {
				DoraXrtHttpServerResponseSetBodyCopy(nativeResponse, content->data.data() + first, length, nullptr);
			}
			return true;
		}
		if (nativeRequest->method != DORA_XRT_HTTP_METHOD_POST) return false;
		if ((path == "/debug/start" || path == "/run") && LuaDebugger::active()) {
			set_response(nativeResponse, 200, R"({"success":false,"message":"Stop the debug session first."})", "application/json");
			return true;
		}
		if (path == "/stop" && LuaDebugger::active()) {
			auto response = LuaDebugger::stop();
			set_response(nativeResponse, 200, response, "application/json");
			return true;
		}
		if (path.starts_with("/debug/") && path != "/debug/start") {
			auto response = LuaDebugger::request(std::string_view(path).substr(7), request.body.toString());
			set_response(nativeResponse, 200, response, "application/json");
			return true;
		}
		if (path == "/upload/resumable") {
			if (std::none_of(self->_files.begin(), self->_files.end(), [](const auto& route) { return route_matches(route.pattern, "/upload"); })) {
				set_response(nativeResponse, 404, {}, {});
				return true;
			}
			auto param = [&](std::string_view name) -> std::string {
				for (size_t i = 0; i + 1 < request.params.size(); i += 2) {
					if (request.params[i].toString() == name) return request.params[i + 1].toString();
				}
				return {};
			};
			uint64_t size = 0, offset = 0;
			if (!HttpUpload::number(param("size"), size) || !HttpUpload::number(param("offset"), offset)) {
				set_response(nativeResponse, 400, {}, {});
				return true;
			}
			auto pending = std::make_shared<PendingLogicResult<std::string>>();
			SharedApplication.invokeInLogic([pending]() { if (!pending->isCancelled()) pending->complete(SharedContent.getWritablePath()); });
			auto workspace = pending->wait(self->_stopping, self->_generation, requestGeneration);
			if (!workspace) { set_logic_busy(nativeResponse); return true; }
			HttpUpload::Store store;
			auto result = store.handle(*workspace, param("path"), param("name"), param("id"), param("hash"),
				size, param("action"), offset, request.body.toString(), param("chunkHash"));
			std::string json = fmt::format(R"({{"offset":{},"complete":{}}})", result.offset, result.complete ? "true" : "false");
			DoraXrtHttpServerResponseSetHeader(nativeResponse, "Cache-Control", "no-store");
			set_response(nativeResponse, result.status, json, "application/json");
			return true;
		}

		for (const auto& route : self->_posts) {
			if (!route_matches(route.pattern, path)) continue;
			auto pending = std::make_shared<PendingLogicResult<HttpServer::Response>>();
			SharedApplication.invokeInLogic([pending, route = &route, request]() {
				if (!pending->isCancelled()) pending->complete(route->handler(request));
			});
			auto response = pending->wait(self->_stopping, self->_generation, requestGeneration);
			if (!response) {
				if (pending->timedOut()) set_logic_busy(nativeResponse); else set_service_unavailable(nativeResponse);
			} else respond(std::move(*response));
			return true;
		}
		for (const auto& route : self->_postScheduled) {
			if (!route_matches(route.pattern, path)) continue;
			auto pending = std::make_shared<PendingLogicResult<HttpServer::Response>>();
			SharedApplication.invokeInLogic([pending, route = &route, request]() {
				if (pending->isCancelled()) return;
				auto scheduleFunc = route->handler(request);
				SharedDirector.getSystemScheduler()->schedule([pending, scheduleFunc = std::move(scheduleFunc)](double) {
					if (pending->isCancelled()) return true;
					auto response = scheduleFunc();
					if (!response) return false;
					pending->complete(std::move(*response));
					return true;
				});
			});
			// Godot project preparation uses the renderer's owner thread and can
			// hold the frame boundary while a cold asset cache is generated.
			const auto timeout = path == "/run" ? 120.0 : LogicDispatchTimeoutSeconds;
			auto response = pending->wait(self->_stopping, self->_generation, requestGeneration, timeout);
			if (!response) {
				if (pending->timedOut()) set_logic_busy(nativeResponse); else set_service_unavailable(nativeResponse);
			} else respond(std::move(*response));
			return true;
		}
		for (const auto& route : self->_files) {
			if (!route_matches(route.pattern, path)) continue;
			auto contentType = DoraXrtHttpServerRequestHeader(nativeRequest, "Content-Type");
			if (!contentType || (!nativeRequest->body && !nativeRequest->bodyFile)) {
				set_response(nativeResponse, 403, {}, {});
				return true;
			}
			std::list<std::string> acceptedFiles;
			struct MultipartContext {
				HttpServer* server;
				const File* route;
				const Request* request;
				DoraXrtHttpServerResponse* response;
				std::list<std::string>* acceptedFiles;
				uint64_t requestGeneration;
			};
			MultipartContext context{self, &route, &request, nativeResponse, &acceptedFiles, requestGeneration};
			auto writePart = [](void* userData, const DoraXrtMultipartFileView* part) {
				auto context = r_cast<MultipartContext*>(userData);
				if (part->bodyLen > DORA_HTTP_UPLOAD_FILE_LIMIT) {
					set_response(context->response, 413, {}, {});
					return 0;
				}
				std::string filename(part->fileName, part->fileNameLen);
				auto accepted = std::make_shared<PendingLogicResult<std::optional<std::string>>>();
				SharedApplication.invokeInLogic([accepted, route = context->route, request = *context->request, filename = std::move(filename)]() {
					if (!accepted->isCancelled()) accepted->complete(route->acceptHandler(request, filename));
				});
				auto acceptedPath = accepted->wait(context->server->_stopping, context->server->_generation, context->requestGeneration);
				if (!acceptedPath) {
					if (accepted->timedOut()) set_logic_busy(context->response); else set_service_unavailable(context->response);
					return 0;
				}
				if (!acceptedPath->has_value()) {
					set_response(context->response, 403, {}, {});
					return 0;
				}
				auto file = std::move(acceptedPath->value());
				auto stream = std::unique_ptr<SDL_IOStream, decltype(&SDL_CloseIO)>(SDL_IOFromFile(file.c_str(), "wb+"), SDL_CloseIO);
				bool written = stream != nullptr;
				if (written && part->bodyFile) {
#if BX_PLATFORM_WINDOWS
					written = _fseeki64(part->bodyFile, s_cast<int64_t>(part->bodyOffset), SEEK_SET) == 0;
#else
					written = fseeko(part->bodyFile, s_cast<off_t>(part->bodyOffset), SEEK_SET) == 0;
#endif
					char buffer[65536];
					for (size_t remaining = part->bodyLen; written && remaining;) {
						auto bytes = std::min(remaining, sizeof(buffer));
						written = fread(buffer, 1, bytes, part->bodyFile) == bytes && SDL_WriteIO(stream.get(), buffer, bytes) == bytes;
						remaining -= bytes;
					}
				} else if (written)
					written = SDL_WriteIO(stream.get(), part->body, part->bodyLen) == part->bodyLen;
				// Closing flushes buffered writes; disk-full failures can surface here.
				if (stream) written = SDL_CloseIO(stream.release()) && written;
				if (!written) {
					SharedContent.remove(file);
					set_response(context->response, 507, {}, {});
					return 0;
				}
				context->acceptedFiles->emplace_back(std::move(file));
				return 1;
			};
			auto multipartResult = nativeRequest->bodyFile
				? DoraXrtMultipartFileForEachFile(contentType, nativeRequest->bodyFile, nativeRequest->bodyLen, DORA_HTTP_UPLOAD_BODY_LIMIT, writePart, &context)
				: DoraXrtMultipartForEachFile(contentType, nativeRequest->body, nativeRequest->bodyLen, DORA_HTTP_UPLOAD_BODY_LIMIT, writePart, &context);
			if (multipartResult <= 0) {
				for (const auto& file : acceptedFiles) SharedContent.remove(file);
			}
			if (multipartResult == 0) {
				set_response(nativeResponse, 400, {}, {});
				return true;
			}
			if (multipartResult < 0) return true;
			auto done = std::make_shared<PendingLogicResult<bool>>();
			SharedApplication.invokeInLogic([done, route = &route, request, acceptedFiles]() {
				if (done->isCancelled()) return;
				bool success = true;
				for (const auto& file : acceptedFiles) {
					if (!route->doneHandler(request, file)) { SharedContent.remove(file); success = false; break; }
				}
				done->complete(success);
			});
			auto success = done->wait(self->_stopping, self->_generation, requestGeneration);
			if (!success) {
				if (done->timedOut()) set_logic_busy(nativeResponse); else set_service_unavailable(nativeResponse);
			} else set_response(nativeResponse, *success ? 200 : 500, {}, {});
			return true;
		}
		return false;
	};
	events.onError = [](void*, int error) { Error("http server error: {}", error); };
	auto server = DoraXrtHttpServerCreate(port, DORA_HTTP_UPLOAD_BODY_LIMIT, &events, this);
	if (!server) return false;
	_server = server;
	_stopping.store(false, std::memory_order_release);
	return true;
}

bool HttpServer::startWS(int port) {
	_webSocketServer = New<WebSocketServer>(this);
	if (!_webSocketServer->init()) {
		_webSocketServer = nullptr;
		return false;
	}
	if (!_webSocketServer->start(port)) {
		_webSocketServer = nullptr;
		return false;
	}
	_webSocketListener = Listener::create("AppWS"s, [this](Event* event) {
		if (_webSocketServer) {
			// Backward compatible:
			// 1) New Lua/C++ style: emit("AppWS", payloadDictionary)
			// 2) Legacy Lua style: emit("AppWS", "Send", msg)
			if (DoraAs<LuaEventArgs>(event)) {
				Dictionary* payload = nullptr;
				if (event->get(payload) && payload) {
					if (payload->get("type"_slice, std::string{}) == "Send"sv) {
						_webSocketServer->send(payload->get("msg"_slice, std::string{}));
					}
				} else {
					std::string eventType;
					std::string msg;
					if (event->get(eventType, msg) && eventType == "Send"sv) {
						_webSocketServer->send(msg);
					}
				}
				return;
			}
			Dictionary* payload = nullptr;
			if (event->get(payload) && payload && payload->get("type"_slice, std::string{}) == "Send"sv) {
				_webSocketServer->send(payload->get("msg"_slice, std::string{}));
			}
		}
	});
	return true;
}

void HttpServer::stop() {
	_stopping.store(true, std::memory_order_release);
	_generation.fetch_add(1, std::memory_order_acq_rel);
	if (_server) {
		auto server = r_cast<DoraXrtHttpServer*>(_server);
		_server = nullptr;
		DoraXrtHttpServerDestroy(server);
	}
	_gets.clear();
	_posts.clear();
	_postScheduled.clear();
	_files.clear();

	if (_webSocketServer) {
		_webSocketServer = nullptr;
	}
	_webSocketListener = nullptr;
}

const char* HttpServer::getVersion() {
	return "2026-05-21";
}

/* HttpClient */

namespace {
std::mutex s_httpClientRequestMutex;
struct HttpRequestState {
	uint64_t id = 0;
	std::atomic_bool cancelling = false;
	std::atomic_bool finished = false;
};
std::unordered_map<uint64_t, std::shared_ptr<HttpRequestState>> s_httpClientRequests;
std::atomic_uint64_t s_httpClientRequestId{0};

static std::shared_ptr<HttpRequestState> register_http_client_request() {
	if (SharedHttpClient.isStopped()) {
		return nullptr;
	}
	std::lock_guard<std::mutex> lock(s_httpClientRequestMutex);
	if (SharedHttpClient.isStopped()) {
		return nullptr;
	}
	auto request = std::make_shared<HttpRequestState>();
	request->id = s_httpClientRequestId.fetch_add(1, std::memory_order_relaxed) + 1;
	s_httpClientRequests.emplace(request->id, request);
	return request;
}

static void unregister_http_client_request(const std::shared_ptr<HttpRequestState>& request) {
	if (!request) {
		return;
	}
	if (request->finished.exchange(true, std::memory_order_relaxed)) {
		return;
	}
	const auto id = request->id;
	if (id == 0) {
		return;
	}
	std::lock_guard<std::mutex> lock(s_httpClientRequestMutex);
	s_httpClientRequests.erase(id);
}

static std::shared_ptr<HttpRequestState> get_http_client_request(uint64_t id) {
	std::lock_guard<std::mutex> lock(s_httpClientRequestMutex);
	if (auto it = s_httpClientRequests.find(id); it != s_httpClientRequests.end()) {
		return it->second;
	}
	return nullptr;
}

static std::vector<std::shared_ptr<HttpRequestState>> snapshot_http_client_requests() {
	std::vector<std::shared_ptr<HttpRequestState>> requests;
	std::lock_guard<std::mutex> lock(s_httpClientRequestMutex);
	requests.reserve(s_httpClientRequests.size());
	for (const auto& item : s_httpClientRequests) {
		requests.push_back(item.second);
	}
	return requests;
}

static unsigned int to_timeout_ms(float timeout) {
	if (!(timeout > 0.0f)) {
		return 0u;
	}
	auto duration = std::chrono::duration_cast<std::chrono::milliseconds>(
		std::chrono::duration<float>(timeout));
	if (duration.count() <= 0) {
		return 1u;
	}
	return s_cast<unsigned int>(duration.count());
}

static int should_cancel_xrt_http(void* userData) {
	auto request = r_cast<HttpRequestState*>(userData);
	return request && request->cancelling.load(std::memory_order_relaxed);
}

static void prepare_xrt_http_headers(
	std::vector<std::string>& headerNames,
	std::vector<std::string>& headerValues,
	std::vector<const char*>& headerNamePtrs,
	std::vector<const char*>& headerValuePtrs,
	const std::vector<std::pair<std::string, std::string>>& headers) {
	headerNames.clear();
	headerValues.clear();
	headerNamePtrs.clear();
	headerValuePtrs.clear();
	headerNames.reserve(headers.size() + 1);
	headerValues.reserve(headers.size() + 1);
	for (const auto& header : headers) {
		headerNames.push_back(header.first);
		headerValues.push_back(header.second);
	}
	headerNamePtrs.reserve(headerNames.size());
	headerValuePtrs.reserve(headerValues.size());
	for (size_t i = 0; i < headerNames.size(); ++i) {
		headerNamePtrs.push_back(headerNames[i].c_str());
		headerValuePtrs.push_back(headerValues[i].c_str());
	}
}

struct XrtPostStreamCompletion {
	std::shared_ptr<HttpClient::ContentHandler> callback;
	std::atomic<size_t> queuedChunks{0};
	std::atomic<size_t> handledChunks{0};
	std::atomic<size_t> queuedBytes{0};
	std::atomic<size_t> handledBytes{0};
	std::atomic_bool finalRequested{false};
	std::atomic_bool finalSuccess{false};
	std::atomic_bool completed{false};
};

struct XrtPostStreamContext {
	std::shared_ptr<HttpRequestState> request;
	std::shared_ptr<HttpClient::ContentPartHandler> partCallback;
	std::shared_ptr<std::atomic<bool>> stopped;
	std::shared_ptr<XrtPostStreamCompletion> completion;
};

static void try_finish_xrt_post_stream_in_logic(const std::shared_ptr<XrtPostStreamCompletion>& completion) {
	if (!completion || !completion->finalRequested.load(std::memory_order_relaxed)) {
		return;
	}
	const auto queuedChunkCount = completion->queuedChunks.load(std::memory_order_relaxed);
	const auto handledChunkCount = completion->handledChunks.load(std::memory_order_relaxed);
	const auto queuedByteCount = completion->queuedBytes.load(std::memory_order_relaxed);
	const auto handledByteCount = completion->handledBytes.load(std::memory_order_relaxed);
	if (handledChunkCount < queuedChunkCount || handledByteCount < queuedByteCount) {
		return;
	}
	if (completion->completed.exchange(true, std::memory_order_relaxed)) {
		return;
	}
	const auto success = completion->finalSuccess.load(std::memory_order_relaxed);
	if (success) {
		(*completion->callback)(""_slice);
	} else {
		(*completion->callback)(std::nullopt);
	}
}

static void request_finish_xrt_post_stream_in_logic(const std::shared_ptr<XrtPostStreamCompletion>& completion, bool success) {
	SharedApplication.invokeInLogic([completion, success]() {
		completion->finalSuccess.store(success, std::memory_order_relaxed);
		completion->finalRequested.store(true, std::memory_order_relaxed);
		try_finish_xrt_post_stream_in_logic(completion);
	});
}

static int on_xrt_post_stream_chunk(const char* data, size_t dataLen, size_t, size_t, void* userData) {
	auto context = r_cast<XrtPostStreamContext*>(userData);
	if (!context || !data || dataLen == 0 || !context->partCallback || !*context->partCallback) {
		return context && context->request && context->request->cancelling.load(std::memory_order_relaxed);
	}
	std::string body(data, dataLen);
	context->completion->queuedChunks.fetch_add(1, std::memory_order_relaxed);
	context->completion->queuedBytes.fetch_add(dataLen, std::memory_order_relaxed);
	SharedApplication.invokeInLogic([request = context->request, partCallback = context->partCallback, stopped = context->stopped, completion = context->completion, body = std::move(body)]() {
		completion->handledChunks.fetch_add(1, std::memory_order_relaxed);
		completion->handledBytes.fetch_add(body.size(), std::memory_order_relaxed);
		if (*stopped) {
			try_finish_xrt_post_stream_in_logic(completion);
			return;
		}
		if ((*partCallback)(body)) {
			*stopped = true;
			request->cancelling.store(true, std::memory_order_relaxed);
		}
		try_finish_xrt_post_stream_in_logic(completion);
	});
	return context->stopped->load(std::memory_order_relaxed) ||
		(context->request && context->request->cancelling.load(std::memory_order_relaxed));
}

struct XrtDownloadStreamContext {
	std::shared_ptr<HttpRequestState> request;
	std::shared_ptr<std::function<bool(bool interrupted, uint64_t current, uint64_t total)>> progress;
	std::shared_ptr<bool> terminalSent; // Only accessed on the logic thread.
	SDL_IOStream* output = nullptr;
	size_t written = 0;
	bool writeFailed = false;
};

static void remove_failed_download(const std::string& path) {
	std::error_code err;
	fs::remove(path, err);
	WarnIf(err, "failed to remove download file \"{}\" due to \"{}\".", path, err.message());
}

static int on_xrt_download_stream_chunk(const char* data, size_t dataLen, size_t current, size_t total, void* userData) {
	auto context = r_cast<XrtDownloadStreamContext*>(userData);
	if (!context || !data || dataLen == 0) {
		return context && context->request && context->request->cancelling.load(std::memory_order_relaxed);
	}
	auto written = SDL_WriteIO(context->output, data, dataLen);
	if (written != dataLen) {
		context->writeFailed = true;
		context->request->cancelling.store(true, std::memory_order_relaxed);
		return 1;
	}
	context->written += written;
	// current == total is the public completion event; only the worker can
	// confirm the HTTP status and flush the last bytes to disk.
	if (current != total) {
		SharedApplication.invokeInLogic([request = context->request, progress = context->progress, terminalSent = context->terminalSent, current = s_cast<uint64_t>(current), total = s_cast<uint64_t>(total)]() {
			if (!*terminalSent && !request->cancelling.load(std::memory_order_relaxed) && (*progress)(false, current, total)) {
				request->cancelling.store(true, std::memory_order_relaxed);
			}
		});
	}
	return context->request->cancelling.load(std::memory_order_relaxed);
}
} // namespace

HttpClient::HttpClient()
	: _stopped(false) {
}

HttpClient::~HttpClient() {
	stop();
}

bool HttpClient::isStopped() const noexcept {
	return _stopped.load(std::memory_order_relaxed);
}

bool HttpClient::cancel(RequestId requestId) {
	auto request = get_http_client_request(requestId);
	if (!request || request->finished.load(std::memory_order_relaxed)) {
		return false;
	}
	request->cancelling.store(true, std::memory_order_relaxed);
	return true;
}

bool HttpClient::isRequestActive(RequestId requestId) const {
	auto request = get_http_client_request(requestId);
	return request && !request->finished.load(std::memory_order_relaxed);
}

void HttpClient::reapDownloadWorkers(bool all) {
	std::lock_guard<std::mutex> lock(_downloadWorkersMutex);
	for (auto it = _downloadWorkers.begin(); it != _downloadWorkers.end();) {
		if (all || it->completed->load(std::memory_order_acquire)) {
			if (it->thread.joinable()) {
				it->thread.join();
			}
			it = _downloadWorkers.erase(it);
		} else {
			++it;
		}
	}
}

HttpClient::RequestId HttpClient::postAsync(String url, std::span<Slice> headers, String json, float timeout, const ContentPartHandler& partCallback, const ContentHandler& callback) {
	if (_stopped.load(std::memory_order_relaxed)) {
		callback(std::nullopt);
		return 0;
	}
	auto request = register_http_client_request();
	if (!request) {
		callback(std::nullopt);
		return 0;
	}
	std::vector<std::pair<std::string, std::string>> postHeaders;
	for (const auto& header : headers) {
		auto parts = header.split(":"sv);
		if (parts.size() == 2) {
			postHeaders.emplace_back(parts.front().toString(), parts.back().toString());
		}
	}
	postHeaders.emplace_back("Content-Type"s, "application/json"s);
	auto callbackFunc = std::make_shared<ContentHandler>(callback);
	auto partCallbackFunc = std::make_shared<ContentPartHandler>(partCallback);
	SharedAsyncThread.run([request, json = json.toString(), timeout, urlStr = url.toString(), partCallbackFunc, callbackFunc, headers = std::move(postHeaders)]() {
		std::vector<std::string> headerNames;
		std::vector<std::string> headerValues;
		std::vector<const char*> headerNamePtrs;
		std::vector<const char*> headerValuePtrs;
		DoraXrtHttpResponse response;
		prepare_xrt_http_headers(headerNames, headerValues, headerNamePtrs, headerValuePtrs, headers);
		if (*partCallbackFunc) {
			auto stopped = std::make_shared<std::atomic<bool>>(false);
			auto completion = std::make_shared<XrtPostStreamCompletion>();
			completion->callback = callbackFunc;
			XrtPostStreamContext streamContext{request, partCallbackFunc, stopped, completion};
			int statusCode = 0;
			auto status = DoraXrtHttpExecuteStream(
				"POST",
				urlStr.c_str(),
				headerNamePtrs.data(),
				headerValuePtrs.data(),
				headerNamePtrs.size(),
				json.data(),
				json.size(),
				to_timeout_ms(timeout),
				0,
				should_cancel_xrt_http,
				request.get(),
				on_xrt_post_stream_chunk,
				&streamContext,
				&statusCode);
			if (status != 0 || statusCode < 200 || statusCode >= 400 || stopped->load(std::memory_order_relaxed)) {
				request_finish_xrt_post_stream_in_logic(completion, false);
			} else {
				request_finish_xrt_post_stream_in_logic(completion, true);
			}
		} else {
			auto status = DoraXrtHttpExecute(
				"POST",
				urlStr.c_str(),
				headerNamePtrs.data(),
				headerValuePtrs.data(),
				headerNamePtrs.size(),
				json.data(),
				json.size(),
				to_timeout_ms(timeout),
				0,
				should_cancel_xrt_http,
				request.get(),
				&response);
			if (status != 0 || response.statusCode < 200 || response.statusCode >= 400) {
				Info("failed to do HTTP POST \"{}\"; network status: {}, HTTP status: {}", urlStr, DoraXrtHttpStatusName(status), response.statusCode);
				SharedApplication.invokeInLogic([callbackFunc]() {
					(*callbackFunc)(std::nullopt);
				});
			} else {
				std::string body(response.body ? response.body : "", response.bodyLen);
				SharedApplication.invokeInLogic([callbackFunc, body = std::move(body)]() {
					(*callbackFunc)(body);
				});
			}
			DoraXrtHttpResponseFree(&response);
		}
		unregister_http_client_request(request);
		return nullptr;
	},
		[partCallbackFunc, callbackFunc](Own<Values>) {
		});
	return request->id;
}

HttpClient::RequestId HttpClient::postAsync(String url, String json, float timeout, const ContentHandler& callback) {
	return postAsync(url, std::span<Slice>{}, json, timeout, nullptr, callback);
}

HttpClient::RequestId HttpClient::postAsync(String url, const std::vector<std::string>& headers, String json, float timeout, const ContentPartHandler& partCallback, const ContentHandler& callback) {
	std::vector<Slice> headerArray(headers.size());
	for (size_t i = 0; i < headers.size(); i++) {
		headerArray[i] = headers[i];
	}
	return postAsync(url, std::span<Slice>(headerArray), json, timeout, partCallback, callback);
}

HttpClient::RequestId HttpClient::postAsync(String url, const std::vector<std::string>& headers, String json, float timeout, const ContentHandler& callback) {
	return postAsync(url, headers, json, timeout, nullptr, callback);
}

HttpClient::RequestId HttpClient::postAsync(String url, Slice headers[], int count, String json, float timeout, const ContentPartHandler& partCallback, const ContentHandler& callback) {
	return postAsync(url, std::span<Slice>(headers, s_cast<size_t>(count)), json, timeout, partCallback, callback);
}

HttpClient::RequestId HttpClient::postAsync(String url, Slice headers[], int count, String json, float timeout, const ContentHandler& callback) {
	return postAsync(url, std::span<Slice>(headers, s_cast<size_t>(count)), json, timeout, nullptr, callback);
}

HttpClient::RequestId HttpClient::getAsync(String url, float timeout, const ContentHandler& callback) {
	if (_stopped.load(std::memory_order_relaxed)) {
		callback(std::nullopt);
		return 0;
	}
	auto request = register_http_client_request();
	if (!request) {
		callback(std::nullopt);
		return 0;
	}
	SharedAsyncThread.run([request, timeout, urlStr = url.toString(), callback]() {
		std::vector<std::string> headerNames;
		std::vector<std::string> headerValues;
		std::vector<const char*> headerNamePtrs;
		std::vector<const char*> headerValuePtrs;
		DoraXrtHttpResponse response;
		prepare_xrt_http_headers(headerNames, headerValues, headerNamePtrs, headerValuePtrs, {});
		auto status = DoraXrtHttpExecute(
			"GET",
			urlStr.c_str(),
			headerNamePtrs.data(),
			headerValuePtrs.data(),
			headerNamePtrs.size(),
			nullptr,
			0,
			to_timeout_ms(timeout),
			0,
			should_cancel_xrt_http,
			request.get(),
			&response);
		if (status != 0 || response.statusCode < 200 || response.statusCode >= 400) {
			Info("failed to do HTTP GET \"{}\"; network status: {}, HTTP status: {}", urlStr, DoraXrtHttpStatusName(status), response.statusCode);
			SharedApplication.invokeInLogic([callback]() {
				callback(std::nullopt);
			});
		} else {
			std::string body(response.body ? response.body : "", response.bodyLen);
			SharedApplication.invokeInLogic([callback, body = std::move(body)]() {
				callback(body);
			});
		}
		DoraXrtHttpResponseFree(&response);
		unregister_http_client_request(request);
	});
	return request->id;
}

HttpClient::RequestId HttpClient::downloadAsync(String url, String filePath, float timeout, const std::function<bool(bool interrupted, uint64_t current, uint64_t total)>& progress) {
	if (_stopped.load(std::memory_order_relaxed)) {
		progress(true, 0, 0);
		return 0;
	}
	auto fileStr = SharedContent.getFullPathForWriting(filePath);
	if (fileStr.empty()) {
		progress(true, 0, 0);
		return 0;
	}
	auto request = register_http_client_request();
	if (!request) {
		progress(true, 0, 0);
		return 0;
	}
	auto progressFunc = std::make_shared<std::function<bool(bool interrupted, uint64_t current, uint64_t total)>>(progress);
	auto completed = std::make_shared<std::atomic_bool>(false);
	auto urlStr = url.toString();
	auto worker = [request, fileStr, urlStr, timeout, progressFunc, completed]() {
		DEFER(completed->store(true, std::memory_order_release));
		auto terminalSent = std::make_shared<bool>(false);
		bool outputOpened = false;
		std::optional<uint64_t> downloaded;
		try {
			if (!request->cancelling.load(std::memory_order_relaxed)) {
				auto stream = std::unique_ptr<SDL_IOStream, decltype(&SDL_CloseIO)>(SDL_IOFromFile(fileStr.c_str(), "wb+"), SDL_CloseIO);
				if (stream) {
					outputOpened = true;
					XrtDownloadStreamContext streamContext{request, progressFunc, terminalSent, stream.get()};
					int statusCode = 0;
					const auto status = DoraXrtHttpExecuteStream(
						"GET",
						urlStr.c_str(),
						nullptr,
						nullptr,
						0,
						nullptr,
						0,
						to_timeout_ms(timeout),
						0,
						should_cancel_xrt_http,
						request.get(),
						on_xrt_download_stream_chunk,
						&streamContext,
						&statusCode);
					const bool closed = SDL_CloseIO(stream.release());
					if (status == 0 && statusCode >= 200 && statusCode < 400 && !streamContext.writeFailed && closed) {
						downloaded = streamContext.written;
					} else {
						Info("failed to download \"{}\"; network status: {}, HTTP status: {}", urlStr, DoraXrtHttpStatusName(status), statusCode);
					}
				} else {
					Error("invalid local file path \"{}\" to download to", fileStr);
				}
			}
		} catch (const std::invalid_argument& ex) {
			Error("invalid url \"{}\" to download due to: {}", urlStr, ex.what());
		} catch (const std::exception& ex) {
			Error("failed to download \"{}\" due to: {}", urlStr, ex.what());
		}
		if (request->cancelling.load(std::memory_order_relaxed)) {
			downloaded.reset();
		}
		if (!downloaded && outputOpened) {
			remove_failed_download(fileStr);
		}
		SharedApplication.invokeInLogic([request, progressFunc, terminalSent, downloaded, fileStr]() {
			// Stream callbacks and this completion can be posted by different threads.
			*terminalSent = true;
			if (downloaded && !request->cancelling.load(std::memory_order_relaxed)) {
				if ((*progressFunc)(false, *downloaded, *downloaded)) {
					request->cancelling.store(true, std::memory_order_relaxed);
				}
			} else {
				if (downloaded) {
					// A queued progress handler canceled after the worker closed the file.
					remove_failed_download(fileStr);
				}
				(*progressFunc)(true, 0, 0);
			}
		});
		unregister_http_client_request(request);
	};
	reapDownloadWorkers(false);
	bool stoppedBeforeStart = false;
	bool startFailed = false;
	std::string startError;
	{
		std::lock_guard<std::mutex> lock(_downloadWorkersMutex);
		if (_stopped.load(std::memory_order_relaxed)) {
			stoppedBeforeStart = true;
		} else {
			bool workerSlotAdded = false;
			try {
				_downloadWorkers.push_back({std::thread{}, completed});
				workerSlotAdded = true;
				_downloadWorkers.back().thread = std::thread(std::move(worker));
			} catch (const std::exception& ex) {
				startFailed = true;
				startError = ex.what();
				if (workerSlotAdded) {
					_downloadWorkers.pop_back();
				}
			}
		}
	}
	if (stoppedBeforeStart || startFailed) {
		if (startFailed) {
			Error("failed to start download worker for \"{}\" due to: {}", urlStr, startError);
		}
		unregister_http_client_request(request);
		progress(true, 0, 0);
		return 0;
	}
	return request->id;
}

void HttpClient::stop() {
	_stopped.store(true, std::memory_order_relaxed);
	auto requests = snapshot_http_client_requests();
	for (const auto& request : requests) {
		if (request) {
			request->cancelling.store(true, std::memory_order_relaxed);
		}
	}
	reapDownloadWorkers(true);
}

NS_DORA_END
