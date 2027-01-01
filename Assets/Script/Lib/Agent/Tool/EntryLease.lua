-- [ts]: EntryLease.ts
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local sleep = ____Dora.sleep -- 2
local owner = "" -- 21
local runId -- 22
--- Wait for the prior Agent test to clean up while the calling command is live.
function ____exports.acquireEntryLease(id, entry, isCancelled) -- 24
	while owner ~= "" and owner ~= id and not isCancelled() do -- 24
		sleep() -- 25
	end -- 25
	if isCancelled() then -- 25
		error("Agent entry request cancelled") -- 26
	end -- 26
	local status = entry.getCurrentEntryStatus() -- 27
	if status.running and (owner ~= id or status.runId ~= runId) then -- 27
		error("A user game is running. Stop the game before running an Agent preview or test.") -- 29
	end -- 29
	owner = id -- 31
end -- 24
function ____exports.recordEntryLeaseRun(id, entry) -- 36
	if owner == id then -- 36
		runId = (entry.getCurrentEntryStatus().runId or 0) + 1 -- 37
	end -- 37
end -- 36
function ____exports.ownsEntryLease(id, entry) -- 39
	local status = entry.getCurrentEntryStatus() -- 40
	return owner == id and status.running and runId ~= nil and status.runId == runId -- 41
end -- 39
function ____exports.canClearEntryAfterCommand(id, entry) -- 43
	return ____exports.ownsEntryLease(id, entry) or owner == "" and not entry.getCurrentEntryStatus().running -- 44
end -- 43
function ____exports.releaseEntryLease(id, entry) -- 46
	if owner ~= id then -- 46
		return nil -- 47
	end -- 47
	local cleanupError -- 48
	do -- 48
		local function ____catch(e) -- 48
			cleanupError = "failed to stop Agent preview: " .. tostring(e) -- 50
		end -- 50
		local ____try, ____hasReturned = pcall(function() -- 50
			if ____exports.ownsEntryLease(id, entry) and not entry.stop() then -- 50
				error("entry refused to stop") -- 49
			end -- 49
		end) -- 49
		if not ____try then -- 49
			____catch(____hasReturned) -- 49
		end -- 49
	end -- 49
	owner = "" -- 51
	runId = nil -- 51
	return cleanupError -- 52
end -- 46
return ____exports -- 46