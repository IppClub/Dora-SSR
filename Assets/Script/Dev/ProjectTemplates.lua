-- [ts]: ProjectTemplates.ts
local ____exports = {} -- 1
local SCRIPT_2D, SCRIPT_3D, HOST_ENTRY -- 1
____exports.folderProjectTypes = { -- 2
	"TypeScript", -- 2
	"TSX", -- 2
	"Teal", -- 2
	"Lua", -- 2
	"YueScript", -- 2
	"Wa", -- 2
	"Godot 2D", -- 2
	"Godot 3D" -- 2
} -- 2
function ____exports.getScriptTemplate(ext) -- 4
	repeat -- 4
		local ____switch3 = ext -- 4
		local ____cond3 = ____switch3 == ".lua" -- 4
		if ____cond3 then -- 4
			return "-- @preview-file on clear\n\n"
		end -- 6
		____cond3 = ____cond3 or ____switch3 == ".tl" -- 6
		if ____cond3 then -- 6
			return "-- @preview-file on clear\n\n"
		end -- 7
		____cond3 = ____cond3 or ____switch3 == ".yue" -- 7
		if ____cond3 then -- 7
			return "-- @preview-file on clear\n_ENV = Dora\nimport global\n\n"
		end -- 8
		____cond3 = ____cond3 or ____switch3 == ".tsx" -- 8
		if ____cond3 then -- 8
			return "// @preview-file on clear nolog\nimport { React, toNode, useRef } from 'DoraX';\nimport {} from 'Dora';\n\n" -- 9
		end -- 9
		____cond3 = ____cond3 or ____switch3 == ".ts" -- 9
		if ____cond3 then -- 9
			return "// @preview-file on clear\nimport {} from 'Dora';\n\n" -- 10
		end -- 10
	until true -- 10
end -- 4
function ____exports.isGodotProjectType(____type) -- 21
	return ____type == "Godot 2D" or ____type == "Godot 3D" -- 22
end -- 21
function ____exports.getGodotProjectTemplate(____type, quotedName) -- 26
	local is3D = ____type == "Godot 3D" -- 27
	return {{name = "project.godot", content = ("config_version=5\n\n[application]\nconfig/name=" .. quotedName) .. "\nrun/main_scene=\"res://main.tscn\"\n\n[display]\nwindow/size/viewport_width=640\nwindow/size/viewport_height=360\nwindow/stretch/mode=\"canvas_items\"\n\n[rendering]\nrenderer/rendering_method=\"mobile\"\nrenderer/rendering_method.mobile=\"mobile\"\nenvironment/defaults/default_clear_color=Color(0.025,0.045,0.08,1)\n"}, {name = "main.tscn", content = ("[gd_scene load_steps=2 format=3]\n\n[ext_resource type=\"Script\" path=\"res://main.gd\" id=\"1\"]\n\n[node name=\"Main\" type=\"" .. (is3D and "Node3D" or "Node2D")) .. "\"]\nscript = ExtResource(\"1\")\n"}, {name = "main.gd", content = is3D and SCRIPT_3D or SCRIPT_2D}, {name = "init.ts", content = HOST_ENTRY}} -- 28
end -- 26
SCRIPT_2D = "extends Node2D\n\nvar elapsed := 0.0\nvar alternate := false\n\nfunc _ready() -> void:\n\tvar title := Label.new()\n\ttitle.text = \"Godot 2D inside Dora\"\n\ttitle.position = Vector2(24, 20)\n\ttitle.add_theme_font_size_override(\"font_size\", 26)\n\tadd_child(title)\n\tvar hint := Label.new()\n\thint.text = \"Click to change the ball color\"\n\thint.position = Vector2(24, 60)\n\thint.add_theme_font_size_override(\"font_size\", 18)\n\tadd_child(hint)\n\nfunc _process(delta: float) -> void:\n\telapsed += delta\n\tqueue_redraw()\n\nfunc _draw() -> void:\n\tdraw_rect(Rect2(20, 110, 600, 220), Color(0.06, 0.11, 0.17))\n\tfor index in range(13):\n\t\tvar x := 32.0 + index * 48.0\n\t\tdraw_line(Vector2(x, 120), Vector2(x, 320), Color(0.12, 0.19, 0.26))\n\tvar ball_position := Vector2(320 + sin(elapsed * 1.4) * 220, 220 + cos(elapsed * 2.0) * 55)\n\tvar color := Color(1, 0.6, 0.2) if alternate else Color(0.12, 0.85, 0.65)\n\tdraw_circle(ball_position, 28, color)\n\nfunc _input(event: InputEvent) -> void:\n\tif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:\n\t\talternate = not alternate\n\t\tqueue_redraw()\n" -- 58
SCRIPT_3D = "extends Node3D\n\nvar cube: MeshInstance3D\n\nfunc _ready() -> void:\n\tcube = MeshInstance3D.new()\n\tcube.mesh = BoxMesh.new()\n\tvar material := StandardMaterial3D.new()\n\tmaterial.albedo_color = Color(0.12, 0.85, 0.65)\n\tmaterial.roughness = 0.55\n\tcube.material_override = material\n\tadd_child(cube)\n\tvar light := DirectionalLight3D.new()\n\tlight.rotation_degrees = Vector3(-40, -30, 0)\n\tlight.light_energy = 1.8\n\tadd_child(light)\n\tvar camera := Camera3D.new()\n\tcamera.position = Vector3(0, 1.2, 3.8)\n\tadd_child(camera)\n\tcamera.look_at(Vector3.ZERO)\n\tcamera.current = true\n\tvar environment := WorldEnvironment.new()\n\tenvironment.environment = Environment.new()\n\tenvironment.environment.background_mode = Environment.BG_COLOR\n\tenvironment.environment.background_color = Color(0.025, 0.045, 0.08)\n\tenvironment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR\n\tenvironment.environment.ambient_light_color = Color(0.6, 0.7, 0.85)\n\tenvironment.environment.ambient_light_energy = 0.5\n\tadd_child(environment)\n\tvar title := Label.new()\n\ttitle.text = \"Godot 3D inside Dora\"\n\ttitle.position = Vector2(24, 20)\n\ttitle.add_theme_font_size_override(\"font_size\", 26)\n\tvar overlay := CanvasLayer.new()\n\tadd_child(overlay)\n\toverlay.add_child(title)\n\nfunc _process(delta: float) -> void:\n\tcube.rotate_y(delta * 0.9)\n\tcube.rotate_x(delta * 0.35)\n" -- 94
local OUTPUT_WIDTH = 1920 -- 136
local OUTPUT_HEIGHT = 1080 -- 137
HOST_ENTRY = ((((((("// @preview-file on clear\nimport { App, Content, Director, GodotNode, Path, View } from 'Dora';\n\n// Godot sources and this Dora host entry share one project directory.\nconst reason = GodotNode.getUnsupportedReason();\nif (reason !== \"\") {\n\tprint(`Godot unavailable: ${reason}`);\n} else {\n\tconst project = Path.getPath(Content.getFullPath(\"project.godot\"));\n\tconst game = GodotNode(project, \"\", " .. tostring(OUTPUT_WIDTH)) .. ", ") .. tostring(OUTPUT_HEIGHT)) .. ", 3);\n\tif (game === undefined) {\n\t\tprint(\"Cannot create GodotNode; check the project path and runtime.\");\n\t} else {\n\t\tgame.addTo(Director.ui);\n\t\tconst started = App.runningTime;\n\t\tlet ready = false;\n\t\tgame.onUpdate(() => {\n\t\t\tconst scale = Math.min(View.size.width / ") .. tostring(OUTPUT_WIDTH)) .. ", View.size.height / ") .. tostring(OUTPUT_HEIGHT)) .. ");\n\t\t\tgame.scaleX = scale;\n\t\t\tgame.scaleY = scale;\n\t\t\tif (game.lastError !== \"\") {\n\t\t\t\tprint(`Godot runtime error: ${game.lastError}`);\n\t\t\t\tgame.removeFromParent();\n\t\t\t\treturn true;\n\t\t\t}\n\t\t\tif (!ready && game.running) {\n\t\t\t\tready = true;\n\t\t\t\tprint(\"Godot project ready\");\n\t\t\t} else if (!ready && App.runningTime - started > 60) {\n\t\t\t\tprint(\"Godot project startup timed out\");\n\t\t\t\tgame.removeFromParent();\n\t\t\t\treturn true;\n\t\t\t}\n\t\t\treturn false;\n\t\t});\n\t}\n}\n" -- 139
return ____exports -- 139