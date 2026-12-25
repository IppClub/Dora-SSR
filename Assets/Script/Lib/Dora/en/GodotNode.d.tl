local Sprite = require("Sprite").Type
local Size = require("Size").Type

-- Godot project rendered into a Dora Sprite; startup is asynchronous.
local record GodotNode

    -- Inherits from `Sprite`. The texture is updated as Godot renders each frame.
    embed Sprite

    -- The resolved Godot project directory or exported `.pck` path.
    const projectPath: string

    -- The requested scene path. An empty string selects the project's main scene.
    const sceneFile: string

    -- The latest startup or runtime error. An empty string means no error has been reported.
    const lastError: string

    -- Whether asynchronous startup has finished and the Godot project is active.
    const running: boolean

    -- The requested pause state of the Godot scene tree.
    const paused: boolean

    -- Whether the Godot project has finished unloading successfully.
    const unloaded: boolean

    -- Removes the node and unloads the Godot project asynchronously. Wait for a successful callback before creating another GodotNode.
    -- @param callback (function) Runs on Dora's logic thread with `ok` and an error message on failure.
    unloadAsync: function(self: GodotNode, callback: function(ok: boolean, error: string))

    -- The current output resolution in pixels. Updates when a resize takes effect.
    const viewportSize: Size

    -- Asynchronously pauses the Godot scene tree. Rendering and nodes set to process while paused keep running.
    pause: function(self: GodotNode)

    -- Asynchronously resumes processing in the Godot scene tree.
    resume: function(self: GodotNode)

    -- Reloads a scene in the same project and retains its Autoloads.
    -- @param sceneFile (string) Optional `res://` scene path. Omit it or pass an empty string to reload the current scene.
    -- @return (boolean) Whether the request was accepted. Asynchronous errors appear in `lastError`.
    restart: function(self: GodotNode, sceneFile?: string): boolean

    -- Requests a new output resolution while keeping the current scene. Use the inherited Sprite transforms to fit the displayed image to the screen at its existing resolution.
    -- @param width (integer) Output width in pixels, from 1 to 8192.
    -- @param height (integer) Output height in pixels, from 1 to 8192.
    -- @return (boolean) Whether the request was accepted. Check `viewportSize` for the applied size and `lastError` for asynchronous errors.
    resizeViewport: function(self: GodotNode, width: integer, height: integer): boolean

    -- Forwards a pointer button event to Godot.
    -- @param x (number) Horizontal output pixel coordinate from the top left, before Sprite transforms.
    -- @param y (number) Vertical output pixel coordinate from the top left, before Sprite transforms.
    -- @param button (integer) Godot mouse button number. 1 is left, 2 is right, and 3 is middle.
    -- @param pressed (boolean) True for press, false for release.
    sendPointer: function(self: GodotNode, x: number, y: number, button: integer, pressed: boolean)

    -- Forwards pointer movement to Godot.
    -- @param x (number) Horizontal output pixel coordinate from the top left, before Sprite transforms.
    -- @param y (number) Vertical output pixel coordinate from the top left, before Sprite transforms.
    sendPointerMove: function(self: GodotNode, x: number, y: number)

    -- Forwards a named key event to Godot. Pair each press with a release.
    -- @param name (string) Godot key name, such as `"Space"`.
    -- @param pressed (boolean) True for press, false for release.
    sendKey: function(self: GodotNode, name: string, pressed: boolean)

    -- Forwards committed text input to Godot.
    -- @param text (string) Committed UTF-8 text.
    sendText: function(self: GodotNode, text: string)
end

-- Creates GodotNodes and exposes the bundled runtime's project tools.
local record GodotNodeClass
    -- Requested rendering method. Set before the first Godot operation. Auto follows the project. Incompatible requests keep the available renderer and show a warning. (auto, forward_plus, mobile, gl_compatibility)
    renderingMethod: string

    -- Checks GPU and graphics backend support after Dora's renderer has initialized.
    -- @return (string) An empty string if supported, otherwise the reason GodotNode is unavailable on this GPU or backend.
    getUnsupportedReason: function(): string

    -- Validates in-memory GDScript, text scenes and resources, shaders or project settings with the bundled runtime without running the project.
    -- @param project (string) Absolute project directory.
    -- @param file (string) Absolute path of the file being checked.
    -- @param content (string) In-memory file contents to check.
    -- @param callback (function) Runs on Dora's logic thread. If `available` is true, `result` is JSON with `success` and `info` diagnostics. Otherwise, it is an error message.
    checkCodeAsync: function(self: GodotNodeClass, project: string, file: string, content: string, callback: function(available: boolean, result: string))

    -- Imports one source asset using the bundled runtime. Stop any running Godot project first.
    -- @param project (string) Absolute project directory.
    -- @param file (string) Absolute path of the source asset.
    -- @param options (string) JSON options, such as `{}` or `{"force":true}`.
    -- @param callback (function) Runs on Dora's logic thread. If `available` is true, `result` is JSON with `success`, `status`, `path`, `output` and `message`. Otherwise, it is an error message.
    importAssetAsync: function(self: GodotNodeClass, project: string, file: string, options: string, callback: function(available: boolean, result: string))

    -- Prepares a writable Godot source project under its `.godot/dora-project/` cache. Stop any running Godot project first. Schedule the import from `init.lua` using `Dora.thread()` or `node:schedule(Dora.once(...))`.
    -- @param directory (string) A directory containing `project.godot` or a repository directory containing the source project.
    -- @param callback (function) Completion callback on Dora's logic thread. If `available` is false, `result` is an error message. Otherwise decode the JSON, check `success` and pass its `project` directory to `GodotNode` on success.
    -- @param progress (function) Optional logic-thread callback with processed and total resource counts. When omitted or nil, the counts are emitted through the global `GodotProjectImportProgress` event. Updates go only to the supplied callback and are throttled to one every 200 ms. A cache hit may finish without progress updates.
    importProjectAsync: function(self: GodotNodeClass, directory: string, callback: function(available: boolean, result: string), progress?: function(completed: integer, total: integer))

    -- Reads the active Godot scene for a matching project without invoking script getters or methods.
    -- @param project (string) Path of the active Godot project to inspect.
    -- @param options (string) JSON inspection options.
    -- @param callback (function) Runs on Dora's logic thread with a JSON inspection report if available, or an error message otherwise.
    inspectRuntimeSceneAsync: function(self: GodotNodeClass, project: string, options: string, callback: function(available: boolean, result: string))

    -- Reads authored metadata from a saved `.tscn` without loading referenced resources or running scripts.
    -- @param project (string) Absolute project directory.
    -- @param file (string) Absolute path of the scene file.
    -- @param options (string) JSON inspection options, such as `{"nodePath":"Player","maxNodes":128}`.
    -- @param callback (function) Runs on Dora's logic thread with a JSON report if available, or an error message otherwise.
    inspectSceneAsync: function(self: GodotNodeClass, project: string, file: string, options: string, callback: function(available: boolean, result: string))

    -- The GodotNode instance type.
    type Type = GodotNode

    -- Creates a GodotNode and starts the project asynchronously. Only one GodotNode may be active at a time.
    -- @param projectPath (string) Dora Content path to a project directory or exported `.pck` file. For a source import, use the returned `project` directory.
    -- @param sceneFile (string) Optional `res://` scene path. Omit it or use an empty string for the project main scene.
    -- @param width (integer) Optional output width in pixels, from 1 to 8192. Defaults to 640.
    -- @param height (integer) Optional output height in pixels, from 1 to 8192. Defaults to 360.
    -- @param buffers (integer) Optional output texture buffer count, from 2 to 4. Defaults to 3.
    -- @return (GodotNode | nil) The new node, or nil if immediate validation fails. Check `running` and `lastError` for the startup result.
    metamethod __call: function(self: GodotNodeClass, projectPath: string, sceneFile?: string, width?: integer, height?: integer, buffers?: integer): GodotNode | nil
end
local godotNodeClass: GodotNodeClass
return godotNodeClass
