// Run with a scratch directory as the only argument.
#include "Basic/WindowsRenderer.h"
#include <cassert>
#include <vector>
using namespace Dora::WindowsRenderer;

static bool launch(std::vector<std::string> args) {
    std::vector<char*> argv;
    for (auto& arg : args) argv.push_back(arg.data());
    overrideChoice.reset();
    return parseArguments(static_cast<int>(argv.size()), argv.data());
}

int main(int argc, char** argv) {
    assert(argc == 2);
    auto dir = std::filesystem::u8path(argv[1]) / "测试";
    std::filesystem::create_directory(dir);
    const auto root = dir.u8string();
    const auto file = (dir / "dora.db").u8string();
    assert(load(root) == Choice::Auto);
    assert(!std::filesystem::exists(dir / "dora.db"));
    std::ofstream(dir / "renderer.txt") << "d3d12";
    assert(load(root) == Choice::D3D12);
    sqlite3* db = nullptr;
    assert(sqlite3_open(file.c_str(), &db) == SQLITE_OK);
    auto exec = [&](const char* sql) {
        assert(sqlite3_exec(db, sql, nullptr, nullptr, nullptr) == SQLITE_OK);
    };
    exec("CREATE TABLE Config(name TEXT PRIMARY KEY,value_num REAL,value_str TEXT,value_bool INTEGER)");
    assert(load(root) == Choice::D3D12);
    exec("INSERT INTO Config(name,value_str) VALUES('windowsRenderer','opengl')");
    assert(launch({"Dora", "--asset", "--renderer=d3d12"}));
    assert(!overrideChoice && load(root) == Choice::OpenGL);
    assert(launch({"Dora", "--renderer=d3d12"}));
    assert(overrideChoice == Choice::D3D12 && load(root) == Choice::OpenGL);
    assert(launch({"Dora", "--renderer", "auto"}));
    assert(overrideChoice == Choice::Auto);
    assert(launch({"Dora", "--renderer", "opengl"}));
    assert(overrideChoice == Choice::OpenGL);
    assert(!launch({"Dora", "--renderer", "vulkan"}));
    assert(!launch({"Dora", "--renderer"}));
    exec("UPDATE Config SET value_str='bad'");
    assert(launch({"Dora"}) && load(root) == Choice::Auto);
    exec("UPDATE Config SET value_str='auto'");
    assert(load(root) == Choice::Auto);
    sqlite3_close(db);
    std::filesystem::remove(dir / "renderer.txt");
    std::filesystem::remove(dir / "dora.db");
    std::filesystem::remove(dir);
}
