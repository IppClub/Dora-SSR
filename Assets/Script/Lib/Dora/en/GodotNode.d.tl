local Sprite = require("Sprite").Type
local Size = require("Size").Type

-- Godot project rendered into a Dora Sprite; startup is asynchronous.
local record GodotNode
    embed Sprite
    readonly projectPath: string
    readonly sceneFile: string
    readonly lastError: string
    readonly running: boolean
    readonly paused: boolean
    readonly unloaded: boolean
    unloadAsync: function(self: GodotNode, callback: function(ok: boolean, error: string))
    readonly viewportSize: Size
    pause: function(self: GodotNode)
    resume: function(self: GodotNode)
    restart: function(self: GodotNode, sceneFile?: string): boolean
    resizeViewport: function(self: GodotNode, width: integer, height: integer): boolean
    sendPointer: function(self: GodotNode, x: number, y: number, button: integer, pressed: boolean)
    sendPointerMove: function(self: GodotNode, x: number, y: number)
    sendKey: function(self: GodotNode, name: string, pressed: boolean)
    sendText: function(self: GodotNode, text: string)
end
local record GodotNodeClass
    getUnsupportedReason: function(): string
    checkCodeAsync: function(self: GodotNodeClass, project: string, file: string, content: string, callback: function(available: boolean, result: string))
    importAssetAsync: function(self: GodotNodeClass, project: string, file: string, options: string, callback: function(available: boolean, result: string))
    importProjectAsync: function(self: GodotNodeClass, directory: string, callback: function(available: boolean, result: string))
    inspectRuntimeSceneAsync: function(self: GodotNodeClass, project: string, options: string, callback: function(available: boolean, result: string))
    inspectSceneAsync: function(self: GodotNodeClass, project: string, file: string, options: string, callback: function(available: boolean, result: string))
    type Type = GodotNode
    metamethod __call: function(self: GodotNodeClass, projectPath: string, sceneFile?: string, width?: integer, height?: integer, buffers?: integer): GodotNode | nil
end
local godotNodeClass: GodotNodeClass
return godotNodeClass
