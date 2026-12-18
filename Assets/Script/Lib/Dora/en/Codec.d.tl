local Texture2D = require("Texture2D").Type

local record CodecClass
	type API = CodecClass
	encodeJpeg: function(rgba: string, width: integer, height: integer): string | nil
	encodeJpeg: function(rgba: string, width: integer, height: integer, done: function(jpeg: string | nil))
	decodeImage: function(png: string, done: function(texture: Texture2D | nil))
	decodeQR: function(pixels: string, width: integer, height: integer): string | nil
	decodeQR: function(pixels: string, width: integer, height: integer, done: function(payload: string | nil))
end

local api: CodecClass
return api
