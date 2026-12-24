// Run with a scratch directory as the only argument.
#include "Basic/WindowsRenderer.h"
#include <cassert>
#include <vector>
using namespace Dora::WindowsRenderer;

static bool launch(std::vector<std::string> args) {
    std::vector<char*> argv;
    for (auto& arg : args) argv.push_back(arg.data());
    overrideChoice.reset();
    preference.reset();
    return parseArguments(static_cast<int>(argv.size()), argv.data());
}

int main(int argc, char** argv) {
    assert(argc == 2);
    const std::string root(argv[1]);
    assert(!std::filesystem::exists(settingsFile(root)));
    assert(load(root) == Choice::Auto);
    assert(save(root, Choice::OpenGL));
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
    std::ofstream(settingsFile(root)) << "bad";
    assert(launch({"Dora"}) && load(root) == Choice::Auto);
    std::filesystem::remove(settingsFile(root));
}
