local hash=require("Crypto").hmacSha256
assert(hash(string.rep("\x0b",20),"Hi There")=="b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7")
print("HMAC vector OK")
local audio=require("Capture")
local socket=require("socket")
print("capture devices",#audio.audioDevices())
local h=audio.openAudio(48000,1)
local untilTime=socket.gettime()+4
repeat
 local phase,b=h:read()
 assert(phase~="error",b)
 if b then assert(#b>0 and #b%2==0); print("48 kHz PCM",#b); break end
 assert(socket.gettime()<untilTime,phase)
 socket.sleep(0.02)
until false
h:close(); h:close(); assert(h:read()=="closed")
-- Start and then stop polling until the bounded session overruns.
local stalled = audio.openAudio(48000, 1)
local deadline = socket.gettime() + 4
repeat
 local phase, bytes = stalled:read()
 assert(phase ~= "error", bytes)
 if phase == "recording" then break end
 assert(socket.gettime() < deadline, phase)
 socket.sleep(0.02)
until false
socket.sleep(2.5)
local phase, reason = stalled:read()
assert(phase == "error" and reason == "capture buffer overrun", reason)
local nextPhase, nextReason = stalled:read()
assert(nextPhase == phase and nextReason == reason)
stalled:close()
assert(stalled:read() == "closed")
print("capture overrun stays observable until close")
local motion=require("MotionSensor")
local sensor,reason=motion.open("accelerometer")
assert(sensor or type(reason) == "string")
if sensor then
 sensor:close()
 local result = table.pack(sensor:read())
 assert(result.n == 2 and result[1] == nil and result[2] == "closed")
end
assert(not pcall(motion.open, "invalid"))
assert(not pcall(audio.openAudio, 48000, 3))
assert(type(require("Codec").decodeImage)=="function")
print("motion, image registration OK")
local camera=require("Capture")
assert(type(camera.openVideo) == "function")
assert(camera.read == nil)
assert(camera.close == nil)
local devices,err=camera.videoDevices()
assert(type(devices)=="table" or err)
local invalid = table.pack(camera.openVideo(0))
assert(invalid.n == 2 and invalid[1] == nil and type(invalid[2]) == "string")
for _, device in ipairs(devices or {}) do
 assert(math.type(device.id) == "integer" and type(device.name) == "string")
 assert(device.position == "front" or device.position == "back" or device.position == "unknown")
end
local qr=require("Codec")
local image=require("Codec")
-- Version 1, level L, payload "Dora". Add a quiet zone and scale by four.
local rows={string.rep(".",29)}
for row in ([[
#######...#.#.#######
#.....#.....#.#.....#
#.###.#.#.#...#.###.#
#.###.#.....#.#.###.#
#.###.#..#.##.#.###.#
#.....#..###..#.....#
#######.#.#.#.#######
........#.#..........
###.#####.#.###...#..
..#....##..#.#.#..###
.###..######.###.#.##
...###.#..####.##..#.
.#...###..##.###.#.##
........#.....#..#.#.
#######.#.#.#...#..##
#.....#.###...#....#.
#.###.#.###.#.#.#..##
#.###.#...##.#.#.#.#.
#.###.#.####.###.##.#
#.....#.######.###.#.
#######.##.#.###..###
]]):gmatch("[.#]+") do rows[#rows+1]="...."..row.."...." end
local blank=rows[1]
for i=1,3 do table.insert(rows,1,blank) end
for i=1,4 do rows[#rows+1]=blank end
for i,row in ipairs(rows) do
 rows[i]=row:gsub(".",function(v) return (v=="#" and "\0" or "\255"):rep(4) end):rep(4)
end
local gray=table.concat(rows)
local rgba=gray:gsub(".",function(v) return v..v..v.."\255" end)
assert(qr.decodeQR(gray,116,116)=="Dora")
assert(qr.decodeQR(rgba,116,116)=="Dora")
local noQr = table.pack(qr.decodeQR(string.rep("\255",116*116),116,116))
assert(noQr.n == 1 and noQr[1] == nil)
assert(not pcall(qr.decodeQR,gray,116,115))
local jpeg=assert(image.encodeJpeg(rgba,116,116))
assert(jpeg:sub(1,2)=="\255\216" and jpeg:sub(-2)=="\255\217")
print("camera enumeration, QR and JPEG OK")
