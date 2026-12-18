-- Open as a Dora runtime project. No physical devices or vibration required.
local D = require("Dora")
local themes = {dark = true, light = true, unknown = true}
assert(themes[D.App.systemTheme])
assert(type(D.App.deviceFormFactor) == "string" and #D.App.deviceFormFactor > 0)
assert(type(D.Keyboard.connected) == "boolean")
assert(type(D.Mouse.connected) == "boolean")

local pad = D.Controller
local ids = pad:getIds()
assert(type(ids) == "table")
for i, id in ipairs(ids) do
	assert(math.type(id) == "integer" and id >= 0)
	assert(i == 1 or ids[i - 1] < id)
end
local absent = -1
assert(pad:getName(absent) == "")
assert(pad:getButtonLabel(absent, "a") == "")
assert(pad:getConnectionState(absent) == "unknown")
assert(pad:getBatteryPercent(absent) == -1)
assert(not pad:vibrate(absent, 0, 0, 0))

local percent = pad:getBatteryPercent(0)
assert(percent == -1 or (percent >= 0 and percent <= 100))
print("Input environment OK", D.App.systemTheme, D.App.deviceFormFactor, pad:getName(0))
