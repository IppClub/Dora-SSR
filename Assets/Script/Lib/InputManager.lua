-- [tsx]: InputManager.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__Class = ____lualib.__TS__Class -- 1
local __TS__ArraySplice = ____lualib.__TS__ArraySplice -- 1
local __TS__ClassExtends = ____lualib.__TS__ClassExtends -- 1
local __TS__ArrayConcat = ____lualib.__TS__ArrayConcat -- 1
local __TS__New = ____lualib.__TS__New -- 1
local Map = ____lualib.Map -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__Iterator = ____lualib.__TS__Iterator -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local ____exports = {} -- 1
local ____DoraX = require("DoraX") -- 1
local React = ____DoraX.React -- 1
local toNode = ____DoraX.toNode -- 1
local reference = ____DoraX.reference -- 1
local ____Dora = require("Dora") -- 2
local Node = ____Dora.Node -- 2
local Vec2 = ____Dora.Vec2 -- 2
local emit = ____Dora.emit -- 2
____exports.Trigger = __TS__Class() -- 16
local Trigger = ____exports.Trigger -- 16
Trigger.name = "Trigger" -- 16
function Trigger.prototype.____constructor(self) -- 17
	self.state = "None" -- 18
	self.progress = 0 -- 19
	self.value = false -- 20
	self.listeners = {} -- 21
end -- 17
function Trigger.prototype.addListener(self, listener) -- 29
	local ____self_listeners_0 = self.listeners -- 29
	____self_listeners_0[#____self_listeners_0 + 1] = listener -- 30
end -- 29
function Trigger.prototype.removeListener(self, listener) -- 32
	do -- 32
		local i = #self.listeners - 1 -- 33
		while i >= 0 do -- 33
			if self.listeners[i + 1] == listener then -- 33
				__TS__ArraySplice(self.listeners, i, 1) -- 35
			end -- 35
			i = i - 1 -- 33
		end -- 33
	end -- 33
end -- 32
function Trigger.prototype.notifyChange(self) -- 39
	if self.onChange then -- 39
		self:onChange() -- 41
	end -- 41
	local listeners = {table.unpack(self.listeners)} -- 43
	for ____, listener in ipairs(listeners) do -- 44
		listener(self) -- 45
	end -- 45
end -- 39
local KeyDownTrigger = __TS__Class() -- 52
KeyDownTrigger.name = "KeyDownTrigger" -- 52
__TS__ClassExtends(KeyDownTrigger, ____exports.Trigger) -- 52
function KeyDownTrigger.prototype.____constructor(self, keys) -- 58
	KeyDownTrigger.____super.prototype.____constructor(self) -- 59
	self.keys = keys -- 60
	self.keyStates = {} -- 61
	self.onKeyDown = function(keyName) -- 62
		if not (self.keyStates[keyName] ~= nil) then -- 62
			return -- 64
		end -- 64
		local oldState = true -- 66
		for ____, state in pairs(self.keyStates) do -- 67
			if oldState then -- 67
				oldState = state -- 68
			end -- 68
		end -- 68
		self.keyStates[keyName] = true -- 70
		if not oldState then -- 70
			local newState = true -- 72
			for ____, state in pairs(self.keyStates) do -- 73
				if newState then -- 73
					newState = state -- 74
				end -- 74
			end -- 74
			if newState then -- 74
				self.state = "Completed" -- 77
				self:notifyChange() -- 78
				self.state = "None" -- 79
			end -- 79
		end -- 79
	end -- 62
	self.onKeyUp = function(keyName) -- 83
		if not (self.keyStates[keyName] ~= nil) then -- 83
			return -- 85
		end -- 85
		self.keyStates[keyName] = false -- 87
	end -- 83
end -- 58
function KeyDownTrigger.prototype.start(self, manager) -- 90
	manager.keyboardEnabled = true -- 91
	for ____, k in ipairs(self.keys) do -- 92
		self.keyStates[k] = false -- 93
	end -- 93
	manager:slot("KeyDown", self.onKeyDown) -- 95
	manager:slot("KeyUp", self.onKeyUp) -- 96
	self.state = "None" -- 97
end -- 90
function KeyDownTrigger.prototype.stop(self, manager) -- 99
	manager:slot("KeyDown"):remove(self.onKeyDown) -- 100
	manager:slot("KeyUp"):remove(self.onKeyUp) -- 101
	self.state = "None" -- 102
end -- 99
local KeyUpTrigger = __TS__Class() -- 106
KeyUpTrigger.name = "KeyUpTrigger" -- 106
__TS__ClassExtends(KeyUpTrigger, ____exports.Trigger) -- 106
function KeyUpTrigger.prototype.____constructor(self, keys) -- 112
	KeyUpTrigger.____super.prototype.____constructor(self) -- 113
	self.keys = keys -- 114
	self.keyStates = {} -- 115
	self.onKeyDown = function(keyName) -- 116
		if not (self.keyStates[keyName] ~= nil) then -- 116
			return -- 118
		end -- 118
		self.keyStates[keyName] = true -- 120
	end -- 116
	self.onKeyUp = function(keyName) -- 122
		if not (self.keyStates[keyName] ~= nil) then -- 122
			return -- 124
		end -- 124
		local oldState = true -- 126
		for ____, state in pairs(self.keyStates) do -- 127
			if oldState then -- 127
				oldState = state -- 128
			end -- 128
		end -- 128
		self.keyStates[keyName] = false -- 130
		if oldState then -- 130
			self.state = "Completed" -- 132
			self:notifyChange() -- 133
			self.state = "None" -- 134
		end -- 134
	end -- 122
end -- 112
function KeyUpTrigger.prototype.start(self, manager) -- 138
	manager.keyboardEnabled = true -- 139
	for ____, k in ipairs(self.keys) do -- 140
		self.keyStates[k] = false -- 141
	end -- 141
	manager:slot("KeyDown", self.onKeyDown) -- 143
	manager:slot("KeyUp", self.onKeyUp) -- 144
	self.state = "None" -- 145
end -- 138
function KeyUpTrigger.prototype.stop(self, manager) -- 147
	manager:slot("KeyDown"):remove(self.onKeyDown) -- 148
	manager:slot("KeyUp"):remove(self.onKeyUp) -- 149
	self.state = "None" -- 150
end -- 147
local KeyPressedTrigger = __TS__Class() -- 154
KeyPressedTrigger.name = "KeyPressedTrigger" -- 154
__TS__ClassExtends(KeyPressedTrigger, ____exports.Trigger) -- 154
function KeyPressedTrigger.prototype.____constructor(self, keys) -- 160
	KeyPressedTrigger.____super.prototype.____constructor(self) -- 161
	self.keys = keys -- 162
	self.keyStates = {} -- 163
	self.onKeyDown = function(keyName) -- 164
		if not (self.keyStates[keyName] ~= nil) then -- 164
			return -- 166
		end -- 166
		self.keyStates[keyName] = true -- 168
		local allDown = true -- 169
		for ____, down in pairs(self.keyStates) do -- 170
			if allDown then -- 170
				allDown = down -- 171
			end -- 171
		end -- 171
		if allDown then -- 171
			self.state = "Completed" -- 174
		end -- 174
	end -- 164
	self.onKeyUp = function(keyName) -- 177
		if not (self.keyStates[keyName] ~= nil) then -- 177
			return -- 179
		end -- 179
		self.keyStates[keyName] = false -- 181
		local allDown = true -- 182
		for ____, down in pairs(self.keyStates) do -- 183
			if allDown then -- 183
				allDown = down -- 184
			end -- 184
		end -- 184
		if not allDown then -- 184
			self.state = "None" -- 187
		end -- 187
	end -- 177
end -- 160
function KeyPressedTrigger.prototype.onUpdate(self, _) -- 191
	if self.state == "Completed" then -- 191
		self:notifyChange() -- 193
	end -- 193
end -- 191
function KeyPressedTrigger.prototype.start(self, manager) -- 196
	manager.keyboardEnabled = true -- 197
	for ____, k in ipairs(self.keys) do -- 198
		self.keyStates[k] = false -- 199
	end -- 199
	manager:slot("KeyDown", self.onKeyDown) -- 201
	manager:slot("KeyUp", self.onKeyUp) -- 202
	self.state = "None" -- 203
end -- 196
function KeyPressedTrigger.prototype.stop(self, manager) -- 205
	manager:slot("KeyDown"):remove(self.onKeyDown) -- 206
	manager:slot("KeyUp"):remove(self.onKeyUp) -- 207
	self.state = "None" -- 208
end -- 205
local KeyHoldTrigger = __TS__Class() -- 212
KeyHoldTrigger.name = "KeyHoldTrigger" -- 212
__TS__ClassExtends(KeyHoldTrigger, ____exports.Trigger) -- 212
function KeyHoldTrigger.prototype.____constructor(self, key, holdTime) -- 219
	KeyHoldTrigger.____super.prototype.____constructor(self) -- 220
	self.key = key -- 221
	self.holdTime = holdTime -- 222
	self.time = 0 -- 223
	self.onKeyDown = function(keyName) -- 224
		if self.key == keyName then -- 224
			self.time = 0 -- 226
			self.state = "Started" -- 227
			self.progress = 0 -- 228
			self:notifyChange() -- 229
		end -- 229
	end -- 224
	self.onKeyUp = function(keyName) -- 232
		repeat -- 232
			local ____switch55 = self.state -- 232
			local ____cond55 = ____switch55 == "Started" or ____switch55 == "Ongoing" or ____switch55 == "Completed" -- 232
			if ____cond55 then -- 232
				break -- 237
			end -- 237
			do -- 237
				return -- 239
			end -- 239
		until true -- 239
		if self.key == keyName then -- 239
			if self.state == "Completed" then -- 239
				self.state = "None" -- 243
			else -- 243
				self.state = "Canceled" -- 245
			end -- 245
			self.progress = 0 -- 247
			self:notifyChange() -- 248
		end -- 248
	end -- 232
end -- 219
function KeyHoldTrigger.prototype.start(self, manager) -- 252
	manager.keyboardEnabled = true -- 253
	manager:slot("KeyDown", self.onKeyDown) -- 254
	manager:slot("KeyUp", self.onKeyUp) -- 255
	self.state = "None" -- 256
	self.progress = 0 -- 257
end -- 252
function KeyHoldTrigger.prototype.onUpdate(self, deltaTime) -- 259
	repeat -- 259
		local ____switch61 = self.state -- 259
		local ____cond61 = ____switch61 == "Started" or ____switch61 == "Ongoing" -- 259
		if ____cond61 then -- 259
			break -- 263
		end -- 263
		do -- 263
			return -- 265
		end -- 265
	until true -- 265
	self.time = self.time + deltaTime -- 267
	if self.time >= self.holdTime then -- 267
		self.state = "Completed" -- 269
		self.progress = 1 -- 270
	else -- 270
		self.state = "Ongoing" -- 272
		self.progress = math.min(self.time / self.holdTime, 1) -- 273
	end -- 273
	self:notifyChange() -- 275
end -- 259
function KeyHoldTrigger.prototype.stop(self, manager) -- 277
	manager:slot("KeyDown"):remove(self.onKeyDown) -- 278
	manager:slot("KeyUp"):remove(self.onKeyUp) -- 279
	self.state = "None" -- 280
	self.progress = 0 -- 281
end -- 277
local KeyTimedTrigger = __TS__Class() -- 285
KeyTimedTrigger.name = "KeyTimedTrigger" -- 285
__TS__ClassExtends(KeyTimedTrigger, ____exports.Trigger) -- 285
function KeyTimedTrigger.prototype.____constructor(self, key, timeWindow) -- 291
	KeyTimedTrigger.____super.prototype.____constructor(self) -- 292
	self.key = key -- 293
	self.timeWindow = timeWindow -- 294
	self.time = 0 -- 295
	self.onKeyDown = function(keyName) -- 296
		repeat -- 296
			local ____switch67 = self.state -- 296
			local ____cond67 = ____switch67 == "Started" or ____switch67 == "Ongoing" or ____switch67 == "Completed" -- 296
			if ____cond67 then -- 296
				break -- 301
			end -- 301
			do -- 301
				return -- 303
			end -- 303
		until true -- 303
		if self.key == keyName and self.time <= self.timeWindow then -- 303
			self.state = "Completed" -- 306
			self.value = self.time -- 307
			self:notifyChange() -- 308
		end -- 308
	end -- 296
end -- 291
function KeyTimedTrigger.prototype.start(self, manager) -- 312
	manager.keyboardEnabled = true -- 313
	manager:slot("KeyDown", self.onKeyDown) -- 314
	self.state = "Started" -- 315
	self.time = 0 -- 316
	self.progress = 0 -- 317
	self.value = false -- 318
	self:notifyChange() -- 319
end -- 312
function KeyTimedTrigger.prototype.onUpdate(self, deltaTime) -- 321
	repeat -- 321
		local ____switch71 = self.state -- 321
		local ____cond71 = ____switch71 == "Started" or ____switch71 == "Ongoing" or ____switch71 == "Completed" -- 321
		if ____cond71 then -- 321
			break -- 326
		end -- 326
		do -- 326
			return -- 328
		end -- 328
	until true -- 328
	self.time = self.time + deltaTime -- 330
	if self.time >= self.timeWindow then -- 330
		if self.state == "Completed" then -- 330
			self.state = "None" -- 333
			self.progress = 0 -- 334
		else -- 334
			self.state = "Canceled" -- 336
			self.progress = 1 -- 337
		end -- 337
	else -- 337
		self.state = "Ongoing" -- 340
		self.progress = math.min(self.time / self.timeWindow, 1) -- 341
	end -- 341
	self:notifyChange() -- 343
end -- 321
function KeyTimedTrigger.prototype.stop(self, manager) -- 345
	manager:slot("KeyDown"):remove(self.onKeyDown) -- 346
	self.state = "None" -- 347
	self.value = false -- 348
	self.progress = 0 -- 349
end -- 345
local KeyDoubleDownTrigger = __TS__Class() -- 353
KeyDoubleDownTrigger.name = "KeyDoubleDownTrigger" -- 353
__TS__ClassExtends(KeyDoubleDownTrigger, ____exports.Trigger) -- 353
function KeyDoubleDownTrigger.prototype.____constructor(self, key, threshold) -- 359
	KeyDoubleDownTrigger.____super.prototype.____constructor(self) -- 360
	self.key = key -- 361
	self.threshold = threshold -- 362
	self.time = 0 -- 363
	self.onKeyDown = function(keyName) -- 364
		if self.key == keyName then -- 364
			if self.state == "None" then -- 364
				self.time = 0 -- 367
				self.state = "Started" -- 368
				self.progress = 0 -- 369
				self:notifyChange() -- 370
			else -- 370
				self.state = "Completed" -- 372
				self:notifyChange() -- 373
				self.state = "None" -- 374
			end -- 374
		end -- 374
	end -- 364
end -- 359
function KeyDoubleDownTrigger.prototype.start(self, manager) -- 379
	manager.keyboardEnabled = true -- 380
	manager:slot("KeyDown", self.onKeyDown) -- 381
	self.state = "None" -- 382
	self.progress = 0 -- 383
end -- 379
function KeyDoubleDownTrigger.prototype.onUpdate(self, deltaTime) -- 385
	repeat -- 385
		local ____switch84 = self.state -- 385
		local ____cond84 = ____switch84 == "Started" or ____switch84 == "Ongoing" -- 385
		if ____cond84 then -- 385
			break -- 389
		end -- 389
		do -- 389
			return -- 391
		end -- 391
	until true -- 391
	self.time = self.time + deltaTime -- 393
	if self.time >= self.threshold then -- 393
		self.state = "None" -- 395
		self.progress = 1 -- 396
	else -- 396
		self.state = "Ongoing" -- 398
		self.progress = math.min(self.time / self.threshold, 1) -- 399
	end -- 399
	self:notifyChange() -- 401
end -- 385
function KeyDoubleDownTrigger.prototype.stop(self, manager) -- 403
	manager:slot("KeyDown"):remove(self.onKeyDown) -- 404
	self.state = "None" -- 405
	self.progress = 0 -- 406
end -- 403
local AnyKeyPressedTrigger = __TS__Class() -- 410
AnyKeyPressedTrigger.name = "AnyKeyPressedTrigger" -- 410
__TS__ClassExtends(AnyKeyPressedTrigger, ____exports.Trigger) -- 410
function AnyKeyPressedTrigger.prototype.____constructor(self) -- 415
	AnyKeyPressedTrigger.____super.prototype.____constructor(self) -- 416
	self.keyStates = {} -- 417
	self.onKeyDown = function(keyName) -- 418
		self.keyStates[keyName] = true -- 419
		self.state = "Completed" -- 420
	end -- 418
	self.onKeyUp = function(keyName) -- 422
		self.keyStates[keyName] = false -- 423
		local down = false -- 424
		for ____, state in pairs(self.keyStates) do -- 425
			if not down then -- 425
				down = state -- 426
			end -- 426
		end -- 426
		if not down then -- 426
			self.state = "None" -- 429
		end -- 429
	end -- 422
end -- 415
function AnyKeyPressedTrigger.prototype.onUpdate(self, _) -- 433
	if self.state == "Completed" then -- 433
		self:notifyChange() -- 435
	end -- 435
end -- 433
function AnyKeyPressedTrigger.prototype.start(self, manager) -- 438
	manager.keyboardEnabled = true -- 439
	manager:slot("KeyDown", self.onKeyDown) -- 440
	manager:slot("KeyUp", self.onKeyUp) -- 441
	self.state = "None" -- 442
end -- 438
function AnyKeyPressedTrigger.prototype.stop(self, manager) -- 444
	manager:slot("KeyDown"):remove(self.onKeyDown) -- 445
	manager:slot("KeyUp", self.onKeyUp) -- 446
	self.state = "None" -- 447
	self.keyStates = {} -- 448
end -- 444
local ButtonDownTrigger = __TS__Class() -- 452
ButtonDownTrigger.name = "ButtonDownTrigger" -- 452
__TS__ClassExtends(ButtonDownTrigger, ____exports.Trigger) -- 452
function ButtonDownTrigger.prototype.____constructor(self, buttons, controllerId) -- 459
	ButtonDownTrigger.____super.prototype.____constructor(self) -- 460
	self.controllerId = controllerId -- 461
	self.buttons = buttons -- 462
	self.buttonStates = {} -- 463
	self.onButtonDown = function(controllerId, buttonName) -- 464
		if self.controllerId ~= controllerId then -- 464
			return -- 466
		end -- 466
		if not (self.buttonStates[buttonName] ~= nil) then -- 466
			return -- 469
		end -- 469
		local oldState = true -- 471
		for ____, state in pairs(self.buttonStates) do -- 472
			if oldState then -- 472
				oldState = state -- 473
			end -- 473
		end -- 473
		self.buttonStates[buttonName] = true -- 475
		if not oldState then -- 475
			local newState = true -- 477
			for ____, state in pairs(self.buttonStates) do -- 478
				if newState then -- 478
					newState = state -- 479
				end -- 479
			end -- 479
			if newState then -- 479
				self.state = "Completed" -- 482
				self:notifyChange() -- 483
				self.state = "None" -- 484
			end -- 484
		end -- 484
	end -- 464
	self.onButtonUp = function(controllerId, buttonName) -- 488
		if self.state == "Completed" then -- 488
			return -- 490
		end -- 490
		if self.controllerId ~= controllerId then -- 490
			return -- 493
		end -- 493
		if not (self.buttonStates[buttonName] ~= nil) then -- 493
			return -- 496
		end -- 496
		self.buttonStates[buttonName] = false -- 498
	end -- 488
end -- 459
function ButtonDownTrigger.prototype.start(self, manager) -- 501
	manager.controllerEnabled = true -- 502
	for ____, k in ipairs(self.buttons) do -- 503
		self.buttonStates[k] = false -- 504
	end -- 504
	manager:slot("ButtonDown", self.onButtonDown) -- 506
	manager:slot("ButtonUp", self.onButtonUp) -- 507
	self.state = "None" -- 508
end -- 501
function ButtonDownTrigger.prototype.stop(self, manager) -- 510
	manager:slot("ButtonDown"):remove(self.onButtonDown) -- 511
	manager:slot("ButtonUp"):remove(self.onButtonUp) -- 512
	self.state = "None" -- 513
	self.value = false -- 514
end -- 510
local ButtonUpTrigger = __TS__Class() -- 518
ButtonUpTrigger.name = "ButtonUpTrigger" -- 518
__TS__ClassExtends(ButtonUpTrigger, ____exports.Trigger) -- 518
function ButtonUpTrigger.prototype.____constructor(self, buttons, controllerId) -- 525
	ButtonUpTrigger.____super.prototype.____constructor(self) -- 526
	self.controllerId = controllerId -- 527
	self.buttons = buttons -- 528
	self.buttonStates = {} -- 529
	self.onButtonDown = function(controllerId, buttonName) -- 530
		if self.controllerId ~= controllerId then -- 530
			return -- 532
		end -- 532
		if not (self.buttonStates[buttonName] ~= nil) then -- 532
			return -- 535
		end -- 535
		self.buttonStates[buttonName] = true -- 537
	end -- 530
	self.onButtonUp = function(controllerId, buttonName) -- 539
		if self.controllerId ~= controllerId then -- 539
			return -- 541
		end -- 541
		if not (self.buttonStates[buttonName] ~= nil) then -- 541
			return -- 544
		end -- 544
		local oldState = true -- 546
		for ____, state in pairs(self.buttonStates) do -- 547
			if oldState then -- 547
				oldState = state -- 548
			end -- 548
		end -- 548
		self.buttonStates[buttonName] = false -- 550
		if oldState then -- 550
			self.state = "Completed" -- 552
			self:notifyChange() -- 553
			self.state = "None" -- 554
		end -- 554
	end -- 539
end -- 525
function ButtonUpTrigger.prototype.start(self, manager) -- 558
	manager.controllerEnabled = true -- 559
	for ____, k in ipairs(self.buttons) do -- 560
		self.buttonStates[k] = false -- 561
	end -- 561
	manager:slot("ButtonDown", self.onButtonDown) -- 563
	manager:slot("ButtonUp", self.onButtonUp) -- 564
	self.state = "None" -- 565
end -- 558
function ButtonUpTrigger.prototype.stop(self, manager) -- 567
	manager:slot("ButtonDown"):remove(self.onButtonDown) -- 568
	manager:slot("ButtonUp"):remove(self.onButtonUp) -- 569
	self.state = "None" -- 570
end -- 567
local ButtonPressedTrigger = __TS__Class() -- 574
ButtonPressedTrigger.name = "ButtonPressedTrigger" -- 574
__TS__ClassExtends(ButtonPressedTrigger, ____exports.Trigger) -- 574
function ButtonPressedTrigger.prototype.____constructor(self, buttons, controllerId) -- 581
	ButtonPressedTrigger.____super.prototype.____constructor(self) -- 582
	self.controllerId = controllerId -- 583
	self.buttons = buttons -- 584
	self.buttonStates = {} -- 585
	self.onButtonDown = function(controllerId, buttonName) -- 586
		if self.controllerId ~= controllerId then -- 586
			return -- 588
		end -- 588
		if not (self.buttonStates[buttonName] ~= nil) then -- 588
			return -- 591
		end -- 591
		self.buttonStates[buttonName] = true -- 593
		local allDown = true -- 594
		for ____, down in pairs(self.buttonStates) do -- 595
			if allDown then -- 595
				allDown = down -- 596
			end -- 596
		end -- 596
		if allDown then -- 596
			self.state = "Completed" -- 599
		end -- 599
	end -- 586
	self.onButtonUp = function(controllerId, buttonName) -- 602
		if self.controllerId ~= controllerId then -- 602
			return -- 604
		end -- 604
		if not (self.buttonStates[buttonName] ~= nil) then -- 604
			return -- 607
		end -- 607
		self.buttonStates[buttonName] = false -- 609
		self.state = "None" -- 610
	end -- 602
end -- 581
function ButtonPressedTrigger.prototype.onUpdate(self, _) -- 613
	local allDown = true -- 614
	for ____, down in pairs(self.buttonStates) do -- 615
		if allDown then -- 615
			allDown = down -- 616
		end -- 616
	end -- 616
	if allDown then -- 616
		self.state = "Completed" -- 619
		self:notifyChange() -- 620
		self.state = "None" -- 621
	end -- 621
end -- 613
function ButtonPressedTrigger.prototype.start(self, manager) -- 624
	manager.controllerEnabled = true -- 625
	for ____, k in ipairs(self.buttons) do -- 626
		self.buttonStates[k] = false -- 627
	end -- 627
	manager:slot("ButtonDown", self.onButtonDown) -- 629
	manager:slot("ButtonUp", self.onButtonUp) -- 630
	self.state = "None" -- 631
end -- 624
function ButtonPressedTrigger.prototype.stop(self, manager) -- 633
	manager:slot("ButtonDown"):remove(self.onButtonDown) -- 634
	manager:slot("ButtonUp"):remove(self.onButtonUp) -- 635
	self.state = "None" -- 636
end -- 633
local ButtonHoldTrigger = __TS__Class() -- 640
ButtonHoldTrigger.name = "ButtonHoldTrigger" -- 640
__TS__ClassExtends(ButtonHoldTrigger, ____exports.Trigger) -- 640
function ButtonHoldTrigger.prototype.____constructor(self, button, holdTime, controllerId) -- 648
	ButtonHoldTrigger.____super.prototype.____constructor(self) -- 649
	self.controllerId = controllerId -- 650
	self.button = button -- 651
	self.holdTime = holdTime -- 652
	self.time = 0 -- 653
	self.onButtonDown = function(controllerId, buttonName) -- 654
		if self.controllerId ~= controllerId then -- 654
			return -- 656
		end -- 656
		if self.button == buttonName then -- 656
			self.time = 0 -- 659
			self.state = "Started" -- 660
			self.progress = 0 -- 661
			self:notifyChange() -- 662
		end -- 662
	end -- 654
	self.onButtonUp = function(controllerId, buttonName) -- 665
		if self.controllerId ~= controllerId then -- 665
			return -- 667
		end -- 667
		repeat -- 667
			local ____switch148 = self.state -- 667
			local ____cond148 = ____switch148 == "Started" or ____switch148 == "Ongoing" or ____switch148 == "Completed" -- 667
			if ____cond148 then -- 667
				break -- 673
			end -- 673
			do -- 673
				return -- 675
			end -- 675
		until true -- 675
		if self.button == buttonName then -- 675
			if self.state == "Completed" then -- 675
				self.state = "None" -- 679
			else -- 679
				self.state = "Canceled" -- 681
			end -- 681
			self.progress = 0 -- 683
			self:notifyChange() -- 684
		end -- 684
	end -- 665
end -- 648
function ButtonHoldTrigger.prototype.start(self, manager) -- 688
	manager.controllerEnabled = true -- 689
	manager:slot("ButtonDown", self.onButtonDown) -- 690
	manager:slot("ButtonUp", self.onButtonUp) -- 691
	self.state = "None" -- 692
	self.progress = 0 -- 693
end -- 688
function ButtonHoldTrigger.prototype.onUpdate(self, deltaTime) -- 695
	repeat -- 695
		local ____switch154 = self.state -- 695
		local ____cond154 = ____switch154 == "Started" or ____switch154 == "Ongoing" -- 695
		if ____cond154 then -- 695
			break -- 699
		end -- 699
		do -- 699
			return -- 701
		end -- 701
	until true -- 701
	self.time = self.time + deltaTime -- 703
	if self.time >= self.holdTime then -- 703
		self.state = "Completed" -- 705
		self.progress = 1 -- 706
	else -- 706
		self.state = "Ongoing" -- 708
		self.progress = math.min(self.time / self.holdTime, 1) -- 709
	end -- 709
	self:notifyChange() -- 711
end -- 695
function ButtonHoldTrigger.prototype.stop(self, manager) -- 713
	manager:slot("ButtonDown"):remove(self.onButtonDown) -- 714
	manager:slot("ButtonUp"):remove(self.onButtonUp) -- 715
	self.state = "None" -- 716
	self.progress = 0 -- 717
end -- 713
local ButtonTimedTrigger = __TS__Class() -- 721
ButtonTimedTrigger.name = "ButtonTimedTrigger" -- 721
__TS__ClassExtends(ButtonTimedTrigger, ____exports.Trigger) -- 721
function ButtonTimedTrigger.prototype.____constructor(self, button, timeWindow, controllerId) -- 728
	ButtonTimedTrigger.____super.prototype.____constructor(self) -- 729
	self.controllerId = controllerId -- 730
	self.button = button -- 731
	self.timeWindow = timeWindow -- 732
	self.time = 0 -- 733
	self.onButtonDown = function(controllerId, buttonName) -- 734
		if self.controllerId ~= controllerId then -- 734
			return -- 736
		end -- 736
		repeat -- 736
			local ____switch161 = self.state -- 736
			local ____cond161 = ____switch161 == "Started" or ____switch161 == "Ongoing" or ____switch161 == "Completed" -- 736
			if ____cond161 then -- 736
				break -- 742
			end -- 742
			do -- 742
				return -- 744
			end -- 744
		until true -- 744
		if self.button == buttonName and self.time <= self.timeWindow then -- 744
			self.state = "Completed" -- 747
			self.value = self.time -- 748
			self:notifyChange() -- 749
		end -- 749
	end -- 734
end -- 728
function ButtonTimedTrigger.prototype.start(self, manager) -- 753
	manager.controllerEnabled = true -- 754
	manager:slot("ButtonDown", self.onButtonDown) -- 755
	self.state = "Started" -- 756
	self.progress = 0 -- 757
	self.time = 0 -- 758
	self.value = false -- 759
	self:notifyChange() -- 760
end -- 753
function ButtonTimedTrigger.prototype.onUpdate(self, deltaTime) -- 762
	repeat -- 762
		local ____switch165 = self.state -- 762
		local ____cond165 = ____switch165 == "Started" or ____switch165 == "Ongoing" or ____switch165 == "Completed" -- 762
		if ____cond165 then -- 762
			break -- 767
		end -- 767
		do -- 767
			return -- 769
		end -- 769
	until true -- 769
	self.time = self.time + deltaTime -- 771
	if self.time >= self.timeWindow then -- 771
		if self.state == "Completed" then -- 771
			self.state = "None" -- 774
			self.progress = 0 -- 775
		else -- 775
			self.state = "Canceled" -- 777
			self.progress = 1 -- 778
		end -- 778
	else -- 778
		self.state = "Ongoing" -- 781
		self.progress = math.min(self.time / self.timeWindow, 1) -- 782
	end -- 782
	self:notifyChange() -- 784
end -- 762
function ButtonTimedTrigger.prototype.stop(self, manager) -- 786
	manager:slot("ButtonDown"):remove(self.onButtonDown) -- 787
	self.state = "None" -- 788
	self.progress = 0 -- 789
end -- 786
local ButtonDoubleDownTrigger = __TS__Class() -- 793
ButtonDoubleDownTrigger.name = "ButtonDoubleDownTrigger" -- 793
__TS__ClassExtends(ButtonDoubleDownTrigger, ____exports.Trigger) -- 793
function ButtonDoubleDownTrigger.prototype.____constructor(self, button, threshold, controllerId) -- 800
	ButtonDoubleDownTrigger.____super.prototype.____constructor(self) -- 801
	self.controllerId = controllerId -- 802
	self.button = button -- 803
	self.threshold = threshold -- 804
	self.time = 0 -- 805
	self.onButtonDown = function(controllerId, buttonName) -- 806
		if self.controllerId ~= controllerId then -- 806
			return -- 808
		end -- 808
		if self.button == buttonName then -- 808
			if self.state == "None" then -- 808
				self.time = 0 -- 812
				self.state = "Started" -- 813
				self.progress = 0 -- 814
				self:notifyChange() -- 815
			else -- 815
				self.state = "Completed" -- 817
				self:notifyChange() -- 818
				self.state = "None" -- 819
			end -- 819
		end -- 819
	end -- 806
end -- 800
function ButtonDoubleDownTrigger.prototype.start(self, manager) -- 824
	manager.controllerEnabled = true -- 825
	manager:slot("ButtonDown", self.onButtonDown) -- 826
	self.state = "None" -- 827
	self.progress = 0 -- 828
end -- 824
function ButtonDoubleDownTrigger.prototype.onUpdate(self, deltaTime) -- 830
	repeat -- 830
		local ____switch179 = self.state -- 830
		local ____cond179 = ____switch179 == "Started" or ____switch179 == "Ongoing" -- 830
		if ____cond179 then -- 830
			break -- 834
		end -- 834
		do -- 834
			return -- 836
		end -- 836
	until true -- 836
	self.time = self.time + deltaTime -- 838
	if self.time >= self.threshold then -- 838
		self.state = "None" -- 840
		self.progress = 1 -- 841
	else -- 841
		self.state = "Ongoing" -- 843
		self.progress = math.min(self.time / self.threshold, 1) -- 844
	end -- 844
	self:notifyChange() -- 846
end -- 830
function ButtonDoubleDownTrigger.prototype.stop(self, manager) -- 848
	manager:slot("ButtonDown"):remove(self.onButtonDown) -- 849
	self.state = "None" -- 850
	self.progress = 0 -- 851
end -- 848
local AnyButtonPressedTrigger = __TS__Class() -- 855
AnyButtonPressedTrigger.name = "AnyButtonPressedTrigger" -- 855
__TS__ClassExtends(AnyButtonPressedTrigger, ____exports.Trigger) -- 855
function AnyButtonPressedTrigger.prototype.____constructor(self, controllerId) -- 861
	AnyButtonPressedTrigger.____super.prototype.____constructor(self) -- 862
	self.controllerId = controllerId -- 863
	self.buttonStates = {} -- 864
	self.onButtonDown = function(controllerId, buttonName) -- 865
		if self.controllerId ~= controllerId then -- 865
			return -- 867
		end -- 867
		self.buttonStates[buttonName] = true -- 869
		self.state = "Completed" -- 870
	end -- 865
	self.onButtonUp = function(controllerId, buttonName) -- 872
		if self.controllerId ~= controllerId then -- 872
			return -- 874
		end -- 874
		self.buttonStates[buttonName] = false -- 876
		local down = false -- 877
		for ____, state in pairs(self.buttonStates) do -- 878
			if not down then -- 878
				down = state -- 879
			end -- 879
		end -- 879
		if not down then -- 879
			self.state = "None" -- 882
		end -- 882
	end -- 872
end -- 861
function AnyButtonPressedTrigger.prototype.onUpdate(self, _) -- 886
	if self.state == "Completed" then -- 886
		self:notifyChange() -- 888
	end -- 888
end -- 886
function AnyButtonPressedTrigger.prototype.start(self, manager) -- 891
	manager.keyboardEnabled = true -- 892
	manager:slot("ButtonDown", self.onButtonDown) -- 893
	manager:slot("ButtonUp", self.onButtonUp) -- 894
	self.state = "None" -- 895
end -- 891
function AnyButtonPressedTrigger.prototype.stop(self, manager) -- 897
	manager:slot("ButtonDown"):remove(self.onButtonDown) -- 898
	manager:slot("ButtonUp", self.onButtonUp) -- 899
	self.state = "None" -- 900
	self.buttonStates = {} -- 901
end -- 897
local JoyStickTrigger = __TS__Class() -- 910
JoyStickTrigger.name = "JoyStickTrigger" -- 910
__TS__ClassExtends(JoyStickTrigger, ____exports.Trigger) -- 910
function JoyStickTrigger.prototype.____constructor(self, joyStickType, controllerId) -- 916
	JoyStickTrigger.____super.prototype.____constructor(self) -- 917
	self.joyStickType = joyStickType -- 918
	self.controllerId = controllerId -- 919
	self.axis = Vec2.zero -- 920
	self.onAxis = function(controllerId, axisName, value) -- 921
		if self.controllerId ~= controllerId then -- 921
			return -- 923
		end -- 923
		repeat -- 923
			local ____switch197 = self.joyStickType -- 923
			local ____cond197 = ____switch197 == "Left" -- 923
			if ____cond197 then -- 923
				do -- 923
					repeat -- 923
						local ____switch199 = axisName -- 923
						local ____cond199 = ____switch199 == "leftx" -- 923
						if ____cond199 then -- 923
							self.axis = Vec2(value, self.axis.y) -- 929
							break -- 930
						end -- 930
						____cond199 = ____cond199 or ____switch199 == "lefty" -- 930
						if ____cond199 then -- 930
							self.axis = Vec2(self.axis.x, value) -- 932
							break -- 933
						end -- 933
					until true -- 933
					break -- 935
				end -- 935
			end -- 935
			____cond197 = ____cond197 or ____switch197 == "Right" -- 935
			if ____cond197 then -- 935
				do -- 935
					repeat -- 935
						local ____switch201 = axisName -- 935
						local ____cond201 = ____switch201 == "rightx" -- 935
						if ____cond201 then -- 935
							self.axis = Vec2(value, self.axis.y) -- 940
							break -- 941
						end -- 941
						____cond201 = ____cond201 or ____switch201 == "righty" -- 941
						if ____cond201 then -- 941
							self.axis = Vec2(self.axis.x, value) -- 943
							break -- 944
						end -- 944
					until true -- 944
					break -- 946
				end -- 946
			end -- 946
		until true -- 946
		self.value = self.axis -- 949
		if self:filterAxis() then -- 949
			self.state = "Completed" -- 951
		else -- 951
			self.state = "None" -- 953
		end -- 953
		self:notifyChange() -- 955
	end -- 921
end -- 916
function JoyStickTrigger.prototype.filterAxis(self) -- 958
	return true -- 959
end -- 958
function JoyStickTrigger.prototype.start(self, manager) -- 961
	self.state = "None" -- 962
	self.value = Vec2.zero -- 963
	manager:slot("Axis", self.onAxis) -- 964
end -- 961
function JoyStickTrigger.prototype.stop(self, manager) -- 966
	self.state = "None" -- 967
	self.value = Vec2.zero -- 968
	manager:slot("Axis"):remove(self.onAxis) -- 969
end -- 966
local JoyStickThresholdTrigger = __TS__Class() -- 973
JoyStickThresholdTrigger.name = "JoyStickThresholdTrigger" -- 973
__TS__ClassExtends(JoyStickThresholdTrigger, JoyStickTrigger) -- 973
function JoyStickThresholdTrigger.prototype.____constructor(self, joyStickType, threshold, controllerId) -- 976
	JoyStickTrigger.prototype.____constructor(self, joyStickType, controllerId) -- 977
	self.threshold = threshold -- 978
end -- 976
function JoyStickThresholdTrigger.prototype.filterAxis(self) -- 980
	return self.axis.length > self.threshold -- 981
end -- 980
local JoyStickDirectionalTrigger = __TS__Class() -- 985
JoyStickDirectionalTrigger.name = "JoyStickDirectionalTrigger" -- 985
__TS__ClassExtends(JoyStickDirectionalTrigger, JoyStickTrigger) -- 985
function JoyStickDirectionalTrigger.prototype.____constructor(self, joyStickType, angle, tolerance, controllerId) -- 989
	JoyStickTrigger.prototype.____constructor(self, joyStickType, controllerId) -- 990
	self.direction = angle -- 991
	self.tolerance = tolerance -- 992
end -- 989
function JoyStickDirectionalTrigger.prototype.filterAxis(self) -- 994
	local currentAngle = -math.deg(math.atan(self.axis.y, self.axis.x)) -- 995
	return math.abs(currentAngle - self.direction) <= self.tolerance -- 996
end -- 994
local JoyStickRangeTrigger = __TS__Class() -- 1000
JoyStickRangeTrigger.name = "JoyStickRangeTrigger" -- 1000
__TS__ClassExtends(JoyStickRangeTrigger, JoyStickTrigger) -- 1000
function JoyStickRangeTrigger.prototype.____constructor(self, joyStickType, minRange, maxRange, controllerId) -- 1004
	JoyStickTrigger.prototype.____constructor(self, joyStickType, controllerId) -- 1005
	self.minRange = math.min(minRange, maxRange) -- 1006
	self.maxRange = math.max(minRange, maxRange) -- 1007
end -- 1004
function JoyStickRangeTrigger.prototype.filterAxis(self) -- 1009
	local magnitude = self.axis.length -- 1010
	return magnitude >= self.minRange and magnitude <= self.maxRange -- 1011
end -- 1009
local SequenceTrigger = __TS__Class() -- 1015
SequenceTrigger.name = "SequenceTrigger" -- 1015
__TS__ClassExtends(SequenceTrigger, ____exports.Trigger) -- 1015
function SequenceTrigger.prototype.____constructor(self, triggers) -- 1018
	SequenceTrigger.____super.prototype.____constructor(self) -- 1019
	self.triggers = triggers -- 1020
	local ____self = self -- 1021
	local function onStateChanged() -- 1022
		____self:onStateChanged() -- 1023
	end -- 1022
	for ____, trigger in ipairs(triggers) do -- 1025
		trigger:addListener(onStateChanged) -- 1026
	end -- 1026
end -- 1018
function SequenceTrigger.prototype.onStateChanged(self) -- 1029
	local completed = true -- 1030
	for ____, trigger in ipairs(self.triggers) do -- 1031
		if trigger.state ~= "Completed" then -- 1031
			completed = false -- 1033
			break -- 1034
		end -- 1034
	end -- 1034
	if completed then -- 1034
		self.state = "Completed" -- 1038
		local newValue = {} -- 1039
		for ____, trigger in ipairs(self.triggers) do -- 1040
			if type(trigger.value) == "table" then -- 1040
				if type(trigger.value) == "userdata" then -- 1040
					newValue[#newValue + 1] = trigger.value -- 1043
				else -- 1043
					newValue = __TS__ArrayConcat(newValue, trigger.value) -- 1045
				end -- 1045
			else -- 1045
				newValue[#newValue + 1] = trigger.value -- 1048
			end -- 1048
		end -- 1048
		self.value = newValue -- 1051
		self:notifyChange() -- 1052
		return -- 1053
	end -- 1053
	local canceled = false -- 1055
	for ____, trigger in ipairs(self.triggers) do -- 1056
		self.progress = math.max(trigger.progress, self.progress) -- 1057
		if trigger.state == "Canceled" then -- 1057
			canceled = true -- 1059
			break -- 1060
		end -- 1060
	end -- 1060
	if canceled then -- 1060
		self.state = "Canceled" -- 1064
		self:notifyChange() -- 1065
		return -- 1066
	end -- 1066
	local onGoing = false -- 1068
	local minProgress = -1 -- 1069
	for ____, trigger in ipairs(self.triggers) do -- 1070
		if trigger.state == "Ongoing" then -- 1070
			minProgress = minProgress < 0 and trigger.progress or math.min(minProgress, trigger.progress) -- 1072
			onGoing = true -- 1073
		end -- 1073
	end -- 1073
	if onGoing then -- 1073
		self.state = "Ongoing" -- 1077
		self.progress = minProgress -- 1078
		self:notifyChange() -- 1079
		return -- 1080
	end -- 1080
	for ____, trigger in ipairs(self.triggers) do -- 1082
		if trigger.state == "Started" then -- 1082
			self.state = "Started" -- 1084
			self.progress = 0 -- 1085
			self:notifyChange() -- 1086
			return -- 1087
		end -- 1087
	end -- 1087
	self.state = "None" -- 1090
	self:notifyChange() -- 1091
end -- 1029
function SequenceTrigger.prototype.start(self, manager) -- 1093
	for ____, trigger in ipairs(self.triggers) do -- 1094
		trigger:start(manager) -- 1095
	end -- 1095
	self.state = "None" -- 1097
	self.progress = 0 -- 1098
	self.value = false -- 1099
end -- 1093
function SequenceTrigger.prototype.onUpdate(self, deltaTime) -- 1101
	for ____, trigger in ipairs(self.triggers) do -- 1102
		if trigger.onUpdate then -- 1102
			trigger:onUpdate(deltaTime) -- 1104
		end -- 1104
	end -- 1104
end -- 1101
function SequenceTrigger.prototype.stop(self, manager) -- 1108
	for ____, trigger in ipairs(self.triggers) do -- 1109
		trigger:stop(manager) -- 1110
	end -- 1110
	self.state = "None" -- 1112
	self.progress = 0 -- 1113
	self.value = false -- 1114
end -- 1108
local SelectorTrigger = __TS__Class() -- 1118
SelectorTrigger.name = "SelectorTrigger" -- 1118
__TS__ClassExtends(SelectorTrigger, ____exports.Trigger) -- 1118
function SelectorTrigger.prototype.____constructor(self, triggers) -- 1121
	SelectorTrigger.____super.prototype.____constructor(self) -- 1122
	self.triggers = triggers -- 1123
	local ____self = self -- 1124
	local function onStateChanged() -- 1125
		____self:onStateChanged() -- 1126
	end -- 1125
	for ____, trigger in ipairs(triggers) do -- 1128
		trigger:addListener(onStateChanged) -- 1129
	end -- 1129
end -- 1121
function SelectorTrigger.prototype.onStateChanged(self) -- 1132
	for ____, trigger in ipairs(self.triggers) do -- 1133
		if trigger.state == "Completed" then -- 1133
			self.state = "Completed" -- 1135
			self.progress = trigger.progress -- 1136
			self.value = trigger.value -- 1137
			self:notifyChange() -- 1138
			return -- 1139
		end -- 1139
	end -- 1139
	local onGoing = false -- 1142
	local maxProgress = 0 -- 1143
	for ____, trigger in ipairs(self.triggers) do -- 1144
		if trigger.state == "Ongoing" then -- 1144
			maxProgress = math.max(maxProgress, trigger.progress) -- 1146
			onGoing = true -- 1147
		end -- 1147
	end -- 1147
	if onGoing then -- 1147
		self.state = "Ongoing" -- 1151
		self.progress = maxProgress -- 1152
		self:notifyChange() -- 1153
		return -- 1154
	end -- 1154
	for ____, trigger in ipairs(self.triggers) do -- 1156
		if trigger.state == "Started" then -- 1156
			self.state = "Started" -- 1158
			self.progress = 0 -- 1159
			self:notifyChange() -- 1160
			return -- 1161
		end -- 1161
	end -- 1161
	local canceled = false -- 1164
	for ____, trigger in ipairs(self.triggers) do -- 1165
		self.progress = math.max(trigger.progress, self.progress) -- 1166
		if trigger.state == "Canceled" then -- 1166
			canceled = true -- 1168
			break -- 1169
		end -- 1169
	end -- 1169
	if canceled then -- 1169
		self.state = "Canceled" -- 1173
		self:notifyChange() -- 1174
	end -- 1174
end -- 1132
function SelectorTrigger.prototype.start(self, manager) -- 1177
	for ____, trigger in ipairs(self.triggers) do -- 1178
		trigger:start(manager) -- 1179
	end -- 1179
	self.state = "None" -- 1181
	self.progress = 0 -- 1182
	self.value = false -- 1183
end -- 1177
function SelectorTrigger.prototype.onUpdate(self, deltaTime) -- 1185
	for ____, trigger in ipairs(self.triggers) do -- 1186
		if trigger.onUpdate then -- 1186
			trigger:onUpdate(deltaTime) -- 1188
		end -- 1188
	end -- 1188
end -- 1185
function SelectorTrigger.prototype.stop(self, manager) -- 1192
	for ____, trigger in ipairs(self.triggers) do -- 1193
		trigger:stop(manager) -- 1194
	end -- 1194
	self.state = "None" -- 1196
	self.progress = 0 -- 1197
	self.value = false -- 1198
end -- 1192
local BlockTrigger = __TS__Class() -- 1202
BlockTrigger.name = "BlockTrigger" -- 1202
__TS__ClassExtends(BlockTrigger, ____exports.Trigger) -- 1202
function BlockTrigger.prototype.____constructor(self, trigger) -- 1205
	BlockTrigger.____super.prototype.____constructor(self) -- 1206
	self.trigger = trigger -- 1207
	local ____self = self -- 1208
	trigger:addListener(function() -- 1209
		____self:onStateChanged() -- 1210
	end) -- 1209
end -- 1205
function BlockTrigger.prototype.onStateChanged(self) -- 1213
	if self.trigger.state == "Completed" then -- 1213
		self.state = "Canceled" -- 1215
	else -- 1215
		self.state = "Completed" -- 1217
	end -- 1217
	self:notifyChange() -- 1219
end -- 1213
function BlockTrigger.prototype.start(self, manager) -- 1221
	self.state = "Completed" -- 1222
	self.trigger:start(manager) -- 1223
end -- 1221
function BlockTrigger.prototype.onUpdate(self, deltaTime) -- 1225
	if self.trigger.onUpdate then -- 1225
		self.trigger:onUpdate(deltaTime) -- 1227
	end -- 1227
end -- 1225
function BlockTrigger.prototype.stop(self, manager) -- 1230
	self.state = "Completed" -- 1231
	self.trigger:stop(manager) -- 1232
end -- 1230
do -- 1230
	function Trigger.KeyDown(combineKeys) -- 1369
		if type(combineKeys) == "string" then -- 1369
			combineKeys = {combineKeys} -- 1371
		end -- 1371
		return __TS__New(KeyDownTrigger, combineKeys) -- 1373
	end -- 1369
	function Trigger.KeyUp(combineKeys) -- 1375
		if type(combineKeys) == "string" then -- 1375
			combineKeys = {combineKeys} -- 1377
		end -- 1377
		return __TS__New(KeyUpTrigger, combineKeys) -- 1379
	end -- 1375
	function Trigger.KeyPressed(combineKeys) -- 1381
		if type(combineKeys) == "string" then -- 1381
			combineKeys = {combineKeys} -- 1383
		end -- 1383
		return __TS__New(KeyPressedTrigger, combineKeys) -- 1385
	end -- 1381
	function Trigger.KeyHold(keyName, holdTime) -- 1387
		return __TS__New(KeyHoldTrigger, keyName, holdTime) -- 1388
	end -- 1387
	function Trigger.KeyDoubleDown(key, threshold) -- 1393
		return __TS__New(KeyDoubleDownTrigger, key, threshold or 0.3) -- 1394
	end -- 1393
	function Trigger.ButtonDown(combineButtons, controllerId) -- 1399
		if type(combineButtons) == "string" then -- 1399
			combineButtons = {combineButtons} -- 1401
		end -- 1401
		return __TS__New(ButtonDownTrigger, combineButtons, controllerId or 0) -- 1403
	end -- 1399
	function Trigger.ButtonUp(combineButtons, controllerId) -- 1405
		if type(combineButtons) == "string" then -- 1405
			combineButtons = {combineButtons} -- 1407
		end -- 1407
		return __TS__New(ButtonUpTrigger, combineButtons, controllerId or 0) -- 1409
	end -- 1405
	function Trigger.ButtonPressed(combineButtons, controllerId) -- 1411
		if type(combineButtons) == "string" then -- 1411
			combineButtons = {combineButtons} -- 1413
		end -- 1413
		return __TS__New(ButtonPressedTrigger, combineButtons, controllerId or 0) -- 1415
	end -- 1411
	function Trigger.ButtonHold(buttonName, holdTime, controllerId) -- 1417
		return __TS__New(ButtonHoldTrigger, buttonName, holdTime, controllerId or 0) -- 1418
	end -- 1417
	function Trigger.ButtonDoubleDown(button, threshold, controllerId) -- 1423
		return __TS__New(ButtonDoubleDownTrigger, button, threshold or 0.3, controllerId or 0) -- 1424
	end -- 1423
	local function isBindingList(input) -- 1241
		return input.key == nil and input.button == nil -- 1242
	end -- 1241
	local function select(triggers) -- 1245
		return #triggers == 1 and triggers[1] or __TS__New(SelectorTrigger, triggers) -- 1246
	end -- 1245
	local function sequence(triggers) -- 1248
		return #triggers == 1 and triggers[1] or __TS__New(SequenceTrigger, triggers) -- 1249
	end -- 1248
	local function down(input) -- 1251
		local key = input.key -- 1252
		if key ~= nil then -- 1252
			return Trigger.KeyDown(key) -- 1254
		end -- 1254
		local buttonInput = input -- 1256
		return Trigger.ButtonDown(buttonInput.button, buttonInput.controllerId) -- 1257
	end -- 1251
	local function up(input) -- 1259
		local key = input.key -- 1260
		if key ~= nil then -- 1260
			return Trigger.KeyUp(key) -- 1262
		end -- 1262
		local buttonInput = input -- 1264
		return Trigger.ButtonUp(buttonInput.button, buttonInput.controllerId) -- 1265
	end -- 1259
	local function pressed(input) -- 1267
		local key = input.key -- 1268
		if key ~= nil then -- 1268
			return Trigger.KeyPressed(key) -- 1270
		end -- 1270
		local buttonInput = input -- 1272
		return Trigger.ButtonPressed(buttonInput.button, buttonInput.controllerId) -- 1273
	end -- 1267
	local function hold(input, holdTime) -- 1275
		local key = input.key -- 1276
		if key ~= nil then -- 1276
			if type(key) == "string" then -- 1276
				return Trigger.KeyHold(key, holdTime) -- 1279
			end -- 1279
			local triggers = {} -- 1281
			for ____, keyName in ipairs(key) do -- 1282
				triggers[#triggers + 1] = Trigger.KeyHold(keyName, holdTime) -- 1283
			end -- 1283
			return sequence(triggers) -- 1285
		end -- 1285
		local buttonInput = input -- 1287
		if type(buttonInput.button) == "string" then -- 1287
			return Trigger.ButtonHold(buttonInput.button, holdTime, buttonInput.controllerId) -- 1289
		end -- 1289
		local triggers = {} -- 1291
		for ____, buttonName in ipairs(buttonInput.button) do -- 1292
			triggers[#triggers + 1] = Trigger.ButtonHold(buttonName, holdTime, buttonInput.controllerId) -- 1293
		end -- 1293
		return sequence(triggers) -- 1295
	end -- 1275
	local function doubleDown(input, threshold) -- 1297
		local key = input.key -- 1298
		if key ~= nil then -- 1298
			if type(key) == "string" then -- 1298
				return Trigger.KeyDoubleDown(key, threshold) -- 1301
			end -- 1301
			local triggers = {} -- 1303
			for ____, keyName in ipairs(key) do -- 1304
				triggers[#triggers + 1] = Trigger.KeyDoubleDown(keyName, threshold) -- 1305
			end -- 1305
			return sequence(triggers) -- 1307
		end -- 1307
		local buttonInput = input -- 1309
		if type(buttonInput.button) == "string" then -- 1309
			return Trigger.ButtonDoubleDown(buttonInput.button, threshold, buttonInput.controllerId) -- 1311
		end -- 1311
		local triggers = {} -- 1313
		for ____, buttonName in ipairs(buttonInput.button) do -- 1314
			triggers[#triggers + 1] = Trigger.ButtonDoubleDown(buttonName, threshold, buttonInput.controllerId) -- 1315
		end -- 1315
		return sequence(triggers) -- 1317
	end -- 1297
	function Trigger.Down(input) -- 1319
		if isBindingList(input) then -- 1319
			local triggers = {} -- 1321
			for ____, binding in ipairs(input) do -- 1322
				triggers[#triggers + 1] = down(binding) -- 1323
			end -- 1323
			return select(triggers) -- 1325
		end -- 1325
		return down(input) -- 1327
	end -- 1319
	function Trigger.Up(input) -- 1329
		if isBindingList(input) then -- 1329
			local triggers = {} -- 1331
			for ____, binding in ipairs(input) do -- 1332
				triggers[#triggers + 1] = up(binding) -- 1333
			end -- 1333
			return select(triggers) -- 1335
		end -- 1335
		return up(input) -- 1337
	end -- 1329
	function Trigger.Pressed(input) -- 1339
		if isBindingList(input) then -- 1339
			local triggers = {} -- 1341
			for ____, binding in ipairs(input) do -- 1342
				triggers[#triggers + 1] = pressed(binding) -- 1343
			end -- 1343
			return select(triggers) -- 1345
		end -- 1345
		return pressed(input) -- 1347
	end -- 1339
	function Trigger.Hold(input, holdTime) -- 1349
		if isBindingList(input) then -- 1349
			local triggers = {} -- 1351
			for ____, binding in ipairs(input) do -- 1352
				triggers[#triggers + 1] = hold(binding, holdTime) -- 1353
			end -- 1353
			return select(triggers) -- 1355
		end -- 1355
		return hold(input, holdTime) -- 1357
	end -- 1349
	function Trigger.Double(input, threshold) -- 1359
		if isBindingList(input) then -- 1359
			local triggers = {} -- 1361
			for ____, binding in ipairs(input) do -- 1362
				triggers[#triggers + 1] = doubleDown(binding, threshold) -- 1363
			end -- 1363
			return select(triggers) -- 1365
		end -- 1365
		return doubleDown(input, threshold) -- 1367
	end -- 1359
	function Trigger.KeyTimed(keyName, timeWindow) -- 1390
		return __TS__New(KeyTimedTrigger, keyName, timeWindow) -- 1391
	end -- 1390
	function Trigger.AnyKeyPressed() -- 1396
		return __TS__New(AnyKeyPressedTrigger) -- 1397
	end -- 1396
	function Trigger.ButtonTimed(buttonName, timeWindow, controllerId) -- 1420
		return __TS__New(ButtonTimedTrigger, buttonName, timeWindow, controllerId or 0) -- 1421
	end -- 1420
	function Trigger.AnyButtonPressed(controllerId) -- 1426
		return __TS__New(AnyButtonPressedTrigger, controllerId or 0) -- 1427
	end -- 1426
	function Trigger.JoyStick(joyStickType, controllerId) -- 1429
		return __TS__New(JoyStickTrigger, joyStickType, controllerId or 0) -- 1430
	end -- 1429
	function Trigger.JoyStickThreshold(joyStickType, threshold, controllerId) -- 1432
		return __TS__New(JoyStickThresholdTrigger, joyStickType, threshold, controllerId or 0) -- 1433
	end -- 1432
	function Trigger.JoyStickDirectional(joyStickType, angle, tolerance, controllerId) -- 1435
		return __TS__New( -- 1436
			JoyStickDirectionalTrigger, -- 1436
			joyStickType, -- 1436
			angle, -- 1436
			tolerance, -- 1436
			controllerId or 0 -- 1436
		) -- 1436
	end -- 1435
	function Trigger.JoyStickRange(joyStickType, minRange, maxRange, controllerId) -- 1438
		return __TS__New( -- 1439
			JoyStickRangeTrigger, -- 1439
			joyStickType, -- 1439
			minRange, -- 1439
			maxRange, -- 1439
			controllerId or 0 -- 1439
		) -- 1439
	end -- 1438
	function Trigger.Sequence(triggers) -- 1441
		return __TS__New(SequenceTrigger, triggers) -- 1442
	end -- 1441
	function Trigger.Selector(triggers) -- 1444
		return __TS__New(SelectorTrigger, triggers) -- 1445
	end -- 1444
	function Trigger.Block(trigger) -- 1447
		return __TS__New(BlockTrigger, trigger) -- 1448
	end -- 1447
end -- 1447
local InputManager = __TS__Class() -- 1469
InputManager.name = "InputManager" -- 1469
function InputManager.prototype.____constructor(self, contexts) -- 1476
	self.manager = Node() -- 1477
	self.contextMap = __TS__New(Map) -- 1478
	self.actionHandlers = __TS__New(Map) -- 1479
	self.actionListeners = __TS__New(Map) -- 1480
	for contextName, actionMap in pairs(contexts) do -- 1481
		local context = contextName -- 1482
		local actions = {} -- 1483
		for actionName, trigger in pairs(actionMap) do -- 1484
			local name = actionName -- 1485
			local eventName = self:getEventName(name) -- 1486
			local action = {name = name, trigger = trigger} -- 1487
			local function listener(current) -- 1488
				local ____current_1 = current -- 1489
				local state = ____current_1.state -- 1489
				local progress = ____current_1.progress -- 1489
				local value = ____current_1.value -- 1489
				emit( -- 1490
					eventName, -- 1490
					state, -- 1490
					progress, -- 1490
					value, -- 1490
					name, -- 1490
					context, -- 1490
					current, -- 1490
					self -- 1490
				) -- 1490
			end -- 1488
			trigger:addListener(listener) -- 1492
			self.actionListeners:set(action, listener) -- 1493
			actions[#actions + 1] = action -- 1494
		end -- 1494
		self.contextMap:set(context, actions) -- 1496
	end -- 1496
	self.contextStack = {} -- 1498
	self.manager:schedule(function(deltaTime) -- 1499
		if #self.contextStack > 0 then -- 1499
			local lastNames = self.contextStack[#self.contextStack] -- 1501
			for ____, name in ipairs(lastNames) do -- 1502
				do -- 1502
					local actions = self.contextMap:get(name) -- 1503
					if actions == nil then -- 1503
						goto __continue366 -- 1505
					end -- 1505
					for ____, action in ipairs(actions) do -- 1507
						if action.trigger.onUpdate then -- 1507
							action.trigger:onUpdate(deltaTime) -- 1509
						end -- 1509
					end -- 1509
				end -- 1509
				::__continue366:: -- 1509
			end -- 1509
		end -- 1509
		return false -- 1514
	end) -- 1499
end -- 1476
function InputManager.prototype.getNode(self) -- 1518
	return self.manager -- 1519
end -- 1518
function InputManager.prototype.setTrigger(self, contextName, actionName, trigger) -- 1522
	local actions = self.contextMap:get(contextName) -- 1523
	if actions == nil then -- 1523
		return false -- 1524
	end -- 1524
	for ____, action in ipairs(actions) do -- 1525
		do -- 1525
			if action.name ~= actionName then -- 1525
				goto __continue375 -- 1526
			end -- 1526
			if action.trigger == trigger then -- 1526
				return true -- 1527
			end -- 1527
			local active = #self.contextStack > 0 and __TS__ArrayIndexOf(self.contextStack[#self.contextStack], contextName) ~= -1 -- 1528
			if active then -- 1528
				action.trigger:stop(self.manager) -- 1530
			end -- 1530
			local listener = self.actionListeners:get(action) -- 1531
			action.trigger:removeListener(listener) -- 1532
			action.trigger = trigger -- 1533
			trigger:addListener(listener) -- 1534
			if active then -- 1534
				trigger:start(self.manager) -- 1535
			end -- 1535
			return true -- 1536
		end -- 1536
		::__continue375:: -- 1536
	end -- 1536
	return false -- 1538
end -- 1522
function InputManager.prototype.getEventName(self, actionName) -- 1541
	return "Input." .. actionName -- 1542
end -- 1541
function InputManager.prototype.addActionHandler(self, actionName, handler, state) -- 1545
	local eventName = self:getEventName(actionName) -- 1546
	local function listener(stateValue, progress, value, action, context, trigger, inputManager) -- 1547
		if state ~= nil and stateValue ~= state then -- 1547
			return -- 1557
		end -- 1557
		handler({ -- 1559
			action = action or actionName, -- 1560
			context = context or "", -- 1561
			state = stateValue, -- 1562
			progress = progress, -- 1563
			value = value, -- 1564
			trigger = trigger, -- 1565
			inputManager = inputManager or self -- 1566
		}) -- 1566
	end -- 1547
	local slot = self.manager:gslot(eventName, listener) -- 1569
	local handlerMap = self.actionHandlers:get(actionName) -- 1570
	if handlerMap == nil then -- 1570
		handlerMap = __TS__New(Map) -- 1572
		self.actionHandlers:set(actionName, handlerMap) -- 1573
	end -- 1573
	local slots = handlerMap:get(handler) -- 1575
	if slots == nil then -- 1575
		slots = {} -- 1577
		handlerMap:set(handler, slots) -- 1578
	end -- 1578
	slots[#slots + 1] = slot -- 1580
end -- 1545
function InputManager.prototype.on(self, actionName, handler) -- 1583
	self:addActionHandler(actionName, handler) -- 1584
end -- 1583
function InputManager.prototype.once(self, actionName, handler) -- 1587
	local eventName = self:getEventName(actionName) -- 1588
	local slot -- 1589
	local function listener(stateValue, progress, value, action, context, trigger, inputManager) -- 1590
		if slot ~= nil then -- 1590
			slot.enabled = false -- 1600
		end -- 1600
		handler({ -- 1602
			action = action or actionName, -- 1603
			context = context or "", -- 1604
			state = stateValue, -- 1605
			progress = progress, -- 1606
			value = value, -- 1607
			trigger = trigger, -- 1608
			inputManager = inputManager or self -- 1609
		}) -- 1609
	end -- 1590
	slot = self.manager:gslot(eventName, listener) -- 1612
	local handlerMap = self.actionHandlers:get(actionName) -- 1613
	if handlerMap == nil then -- 1613
		handlerMap = __TS__New(Map) -- 1615
		self.actionHandlers:set(actionName, handlerMap) -- 1616
	end -- 1616
	local slots = handlerMap:get(handler) -- 1618
	if slots == nil then -- 1618
		slots = {} -- 1620
		handlerMap:set(handler, slots) -- 1621
	end -- 1621
	slots[#slots + 1] = slot -- 1623
end -- 1587
function InputManager.prototype.off(self, actionName, handler) -- 1626
	local handlerMap = self.actionHandlers:get(actionName) -- 1627
	if handlerMap == nil then -- 1627
		return -- 1629
	end -- 1629
	local slots = handlerMap:get(handler) -- 1631
	if slots == nil then -- 1631
		return -- 1633
	end -- 1633
	for ____, slot in ipairs(slots) do -- 1635
		slot.enabled = false -- 1636
	end -- 1636
	handlerMap:delete(handler) -- 1638
end -- 1626
function InputManager.prototype.onCompleted(self, actionName, handler) -- 1641
	self:addActionHandler(actionName, handler, "Completed") -- 1642
end -- 1641
function InputManager.prototype.pushContext(self, contextNames) -- 1645
	if type(contextNames) == "string" then -- 1645
		contextNames = {contextNames} -- 1647
	end -- 1647
	local exist = true -- 1649
	for ____, name in ipairs(contextNames) do -- 1650
		if exist then -- 1650
			exist = self.contextMap:has(name) -- 1651
		end -- 1651
	end -- 1651
	if not exist then -- 1651
		print("[Dora Error] got non-existed context name from " .. table.concat(contextNames, ", ")) -- 1654
		return false -- 1655
	else -- 1655
		if #self.contextStack > 0 then -- 1655
			local lastNames = self.contextStack[#self.contextStack] -- 1658
			for ____, name in ipairs(lastNames) do -- 1659
				do -- 1659
					local actions = self.contextMap:get(name) -- 1660
					if actions == nil then -- 1660
						goto __continue406 -- 1662
					end -- 1662
					for ____, action in ipairs(actions) do -- 1664
						action.trigger:stop(self.manager) -- 1665
					end -- 1665
				end -- 1665
				::__continue406:: -- 1665
			end -- 1665
		end -- 1665
		local ____self_contextStack_2 = self.contextStack -- 1665
		____self_contextStack_2[#____self_contextStack_2 + 1] = contextNames -- 1669
		for ____, name in ipairs(contextNames) do -- 1670
			do -- 1670
				local actions = self.contextMap:get(name) -- 1671
				if actions == nil then -- 1671
					goto __continue411 -- 1673
				end -- 1673
				for ____, action in ipairs(actions) do -- 1675
					action.trigger:start(self.manager) -- 1676
				end -- 1676
			end -- 1676
			::__continue411:: -- 1676
		end -- 1676
		return true -- 1679
	end -- 1679
end -- 1645
function InputManager.prototype.popContext(self, count) -- 1683
	if count == nil then -- 1683
		count = 1 -- 1684
	end -- 1684
	if #self.contextStack < count then -- 1684
		return false -- 1686
	end -- 1686
	for i = 1, count do -- 1686
		local lastNames = self.contextStack[#self.contextStack] -- 1689
		for ____, name in ipairs(lastNames) do -- 1690
			do -- 1690
				local actions = self.contextMap:get(name) -- 1691
				if actions == nil then -- 1691
					goto __continue419 -- 1693
				end -- 1693
				for ____, action in ipairs(actions) do -- 1695
					action.trigger:stop(self.manager) -- 1696
				end -- 1696
			end -- 1696
			::__continue419:: -- 1696
		end -- 1696
		table.remove(self.contextStack) -- 1699
		if #self.contextStack > 0 then -- 1699
			local lastNames = self.contextStack[#self.contextStack] -- 1701
			for ____, name in ipairs(lastNames) do -- 1702
				do -- 1702
					local actions = self.contextMap:get(name) -- 1703
					if actions == nil then -- 1703
						goto __continue425 -- 1705
					end -- 1705
					for ____, action in ipairs(actions) do -- 1707
						action.trigger:start(self.manager) -- 1708
					end -- 1708
				end -- 1708
				::__continue425:: -- 1708
			end -- 1708
		end -- 1708
	end -- 1708
	return true -- 1713
end -- 1683
function InputManager.prototype.emitKeyDown(self, keyName) -- 1716
	self.manager:emit("KeyDown", keyName) -- 1717
end -- 1716
function InputManager.prototype.emitKeyUp(self, keyName) -- 1720
	self.manager:emit("KeyUp", keyName) -- 1721
end -- 1720
function InputManager.prototype.emitButtonDown(self, buttonName, controllerId) -- 1724
	self.manager:emit("ButtonDown", controllerId or 0, buttonName) -- 1725
end -- 1724
function InputManager.prototype.emitButtonUp(self, buttonName, controllerId) -- 1728
	self.manager:emit("ButtonUp", controllerId or 0, buttonName) -- 1729
end -- 1728
function InputManager.prototype.emitAxis(self, axisName, value, controllerId) -- 1732
	self.manager:emit("Axis", controllerId or 0, axisName, value) -- 1733
end -- 1732
function InputManager.prototype.destroy(self) -- 1736
	if #self.contextStack > 0 then -- 1736
		self:popContext(#self.contextStack) -- 1737
	end -- 1737
	for ____, ____value in __TS__Iterator(self.actionListeners) do -- 1738
		local action = ____value[1] -- 1738
		local listener = ____value[2] -- 1738
		action.trigger:removeListener(listener) -- 1739
	end -- 1739
	self.actionListeners:clear() -- 1741
	self:getNode():removeFromParent() -- 1742
	self.manager:cleanup() -- 1743
	self.actionHandlers:clear() -- 1744
	self.contextStack = {} -- 1745
end -- 1736
function ____exports.CreateManager(contexts) -- 1749
	return __TS__New(InputManager, contexts) -- 1750
end -- 1749
function ____exports.DPad(props) -- 1762
	local ____props_3 = props -- 1769
	local width = ____props_3.width -- 1769
	if width == nil then -- 1769
		width = 40 -- 1764
	end -- 1764
	local height = ____props_3.height -- 1764
	if height == nil then -- 1764
		height = 40 -- 1765
	end -- 1765
	local offset = ____props_3.offset -- 1765
	if offset == nil then -- 1765
		offset = 5 -- 1766
	end -- 1766
	local color = ____props_3.color -- 1766
	if color == nil then -- 1766
		color = 4294967295 -- 1767
	end -- 1767
	local primaryOpacity = ____props_3.primaryOpacity -- 1767
	if primaryOpacity == nil then -- 1767
		primaryOpacity = 0.3 -- 1768
	end -- 1768
	local halfSize = height + width / 2 + offset -- 1770
	local dOffset = height / 2 + width / 2 + offset -- 1771
	local function DPadButton(props) -- 1773
		local hw = width / 2 -- 1774
		local drawNode = reference() -- 1775
		return React.createElement( -- 1776
			"node", -- 1776
			__TS__ObjectAssign( -- 1776
				{}, -- 1776
				props, -- 1777
				{ -- 1777
					width = width, -- 1777
					height = height, -- 1777
					onTapBegan = function() -- 1777
						if drawNode.current then -- 1777
							drawNode.current.opacity = 1 -- 1780
						end -- 1780
					end, -- 1778
					onTapEnded = function() -- 1778
						if drawNode.current then -- 1778
							drawNode.current.opacity = primaryOpacity -- 1785
						end -- 1785
					end -- 1783
				} -- 1783
			), -- 1783
			React.createElement( -- 1783
				"draw-node", -- 1783
				{ref = drawNode, y = -hw, x = hw, opacity = primaryOpacity}, -- 1783
				React.createElement( -- 1783
					"polygon-shape", -- 1783
					{ -- 1783
						verts = { -- 1783
							Vec2(-hw, hw + height), -- 1791
							Vec2(hw, hw + height), -- 1792
							Vec2(hw, hw), -- 1793
							Vec2.zero, -- 1794
							Vec2(-hw, hw) -- 1795
						}, -- 1795
						fillColor = color -- 1795
					} -- 1795
				) -- 1795
			) -- 1795
		) -- 1795
	end -- 1773
	local function onMount(buttonName) -- 1802
		return function(node) -- 1803
			node:slot( -- 1804
				"TapBegan", -- 1804
				function() return props.inputManager:emitButtonDown(buttonName) end -- 1804
			) -- 1804
			node:slot( -- 1805
				"TapEnded", -- 1805
				function() return props.inputManager:emitButtonUp(buttonName) end -- 1805
			) -- 1805
		end -- 1803
	end -- 1802
	local up = reference() -- 1809
	local down = reference() -- 1810
	local left = reference() -- 1811
	local right = reference() -- 1812
	local center = reference() -- 1813
	local current -- 1815
	local function clearButton() -- 1817
		if current then -- 1817
			current:emit("TapEnded") -- 1819
			current = nil -- 1820
		end -- 1820
	end -- 1817
	local function changeToButton(node) -- 1824
		if current ~= node then -- 1824
			clearButton() -- 1826
			current = node -- 1827
			current:emit("TapBegan") -- 1828
		end -- 1828
	end -- 1824
	local function touchForButton(touch) -- 1832
		if not up.current or not down.current or not left.current or not right.current or not center.current then -- 1832
			return -- 1833
		end -- 1833
		local menu = up.current.parent -- 1834
		if not menu then -- 1834
			return -- 1835
		end -- 1835
		local wp = menu:convertToWorldSpace(touch.location) -- 1836
		local ____temp_4 = center.current:convertToNodeSpace(wp) -- 1837
		local x = ____temp_4.x -- 1837
		local y = ____temp_4.y -- 1837
		local hw = (width + offset * 2) / 2 -- 1838
		x = x - hw -- 1839
		y = y - hw -- 1839
		local angle = math.deg(math.atan(y, x)) -- 1840
		if 45 <= angle and angle < 145 then -- 1840
			changeToButton(up.current) -- 1842
		elseif -45 <= angle and angle < 45 then -- 1842
			changeToButton(right.current) -- 1844
		elseif -145 <= angle and angle < -45 then -- 1844
			changeToButton(down.current) -- 1846
		else -- 1846
			changeToButton(left.current) -- 1848
		end -- 1848
	end -- 1832
	return React.createElement( -- 1852
		"align-node", -- 1852
		{style = {width = halfSize * 2, height = halfSize * 2}}, -- 1852
		React.createElement( -- 1852
			"menu", -- 1852
			{x = halfSize, y = halfSize, width = halfSize * 2, height = halfSize * 2}, -- 1852
			React.createElement( -- 1852
				DPadButton, -- 1855
				{ -- 1855
					ref = up, -- 1855
					x = halfSize, -- 1855
					y = dOffset + halfSize, -- 1855
					onMount = onMount("dpup") -- 1855
				} -- 1855
			), -- 1855
			React.createElement( -- 1855
				DPadButton, -- 1856
				{ -- 1856
					ref = down, -- 1856
					x = halfSize, -- 1856
					y = -dOffset + halfSize, -- 1856
					angle = 180, -- 1856
					onMount = onMount("dpdown") -- 1856
				} -- 1856
			), -- 1856
			React.createElement( -- 1856
				DPadButton, -- 1857
				{ -- 1857
					ref = right, -- 1857
					x = dOffset + halfSize, -- 1857
					y = halfSize, -- 1857
					angle = 90, -- 1857
					onMount = onMount("dpright") -- 1857
				} -- 1857
			), -- 1857
			React.createElement( -- 1857
				DPadButton, -- 1858
				{ -- 1858
					ref = left, -- 1858
					x = -dOffset + halfSize, -- 1858
					y = halfSize, -- 1858
					angle = -90, -- 1858
					onMount = onMount("dpleft") -- 1858
				} -- 1858
			), -- 1858
			React.createElement( -- 1858
				"node", -- 1858
				{ -- 1858
					ref = center, -- 1858
					x = halfSize, -- 1858
					y = halfSize, -- 1858
					width = width + offset * 2, -- 1858
					height = width + offset * 2, -- 1858
					onTapBegan = function(touch) return touchForButton(touch) end, -- 1858
					onTapMoved = function(touch) return touchForButton(touch) end, -- 1858
					onTapEnded = function() return clearButton() end -- 1858
				} -- 1858
			) -- 1858
		) -- 1858
	) -- 1858
end -- 1762
function ____exports.CreateDPad(props) -- 1869
	return toNode(React.createElement( -- 1870
		____exports.DPad, -- 1870
		__TS__ObjectAssign({}, props) -- 1870
	)) -- 1870
end -- 1869
local function Button(props) -- 1886
	local ____props_5 = props -- 1894
	local x = ____props_5.x -- 1894
	local y = ____props_5.y -- 1894
	local onMount = ____props_5.onMount -- 1894
	local text = ____props_5.text -- 1894
	local fontName = ____props_5.fontName -- 1894
	if fontName == nil then -- 1894
		fontName = "sarasa-mono-sc-regular" -- 1890
	end -- 1890
	local buttonSize = ____props_5.buttonSize -- 1890
	local color = ____props_5.color -- 1890
	if color == nil then -- 1890
		color = 4294967295 -- 1892
	end -- 1892
	local primaryOpacity = ____props_5.primaryOpacity -- 1892
	if primaryOpacity == nil then -- 1892
		primaryOpacity = 0.3 -- 1893
	end -- 1893
	local drawNode = reference() -- 1895
	return React.createElement( -- 1896
		"node", -- 1896
		{ -- 1896
			x = x, -- 1896
			y = y, -- 1896
			onMount = onMount, -- 1896
			width = buttonSize * 2, -- 1896
			height = buttonSize * 2, -- 1896
			onTapBegan = function() -- 1896
				if drawNode.current then -- 1896
					drawNode.current.opacity = 1 -- 1900
				end -- 1900
			end, -- 1898
			onTapEnded = function() -- 1898
				if drawNode.current then -- 1898
					drawNode.current.opacity = primaryOpacity -- 1905
				end -- 1905
			end -- 1903
		}, -- 1903
		React.createElement( -- 1903
			"draw-node", -- 1903
			{ref = drawNode, x = buttonSize, y = buttonSize, opacity = primaryOpacity}, -- 1903
			React.createElement("dot-shape", {radius = buttonSize, color = color}) -- 1903
		), -- 1903
		React.createElement("label", { -- 1903
			x = buttonSize, -- 1903
			y = buttonSize, -- 1903
			scaleX = 0.5, -- 1903
			scaleY = 0.5, -- 1903
			color3 = color, -- 1903
			opacity = primaryOpacity + 0.2, -- 1903
			fontName = fontName, -- 1903
			fontSize = buttonSize * 2 -- 1903
		}, text) -- 1903
	) -- 1903
end -- 1886
function ____exports.JoyStick(props) -- 1931
	local hat = reference() -- 1932
	local ____props_6 = props -- 1942
	local moveSize = ____props_6.moveSize -- 1942
	if moveSize == nil then -- 1942
		moveSize = 70 -- 1934
	end -- 1934
	local hatSize = ____props_6.hatSize -- 1934
	if hatSize == nil then -- 1934
		hatSize = 40 -- 1935
	end -- 1935
	local stickType = ____props_6.stickType -- 1935
	if stickType == nil then -- 1935
		stickType = "Left" -- 1936
	end -- 1936
	local color = ____props_6.color -- 1936
	if color == nil then -- 1936
		color = 4294967295 -- 1937
	end -- 1937
	local primaryOpacity = ____props_6.primaryOpacity -- 1937
	if primaryOpacity == nil then -- 1937
		primaryOpacity = 0.3 -- 1938
	end -- 1938
	local secondaryOpacity = ____props_6.secondaryOpacity -- 1938
	if secondaryOpacity == nil then -- 1938
		secondaryOpacity = 0.1 -- 1939
	end -- 1939
	local fontName = ____props_6.fontName -- 1939
	if fontName == nil then -- 1939
		fontName = "sarasa-mono-sc-regular" -- 1940
	end -- 1940
	local buttonSize = ____props_6.buttonSize -- 1940
	if buttonSize == nil then -- 1940
		buttonSize = 20 -- 1941
	end -- 1941
	local visualBound = math.max(moveSize - hatSize, 0) -- 1943
	local stickButton = stickType == "Left" and "leftstick" or "rightstick" -- 1944
	local function updatePosition(node, location) -- 1946
		if location.length > visualBound then -- 1946
			node.position = location:normalize():mul(visualBound) -- 1948
		else -- 1948
			node.position = location -- 1950
		end -- 1950
		repeat -- 1950
			local ____switch474 = stickType -- 1950
			local ____cond474 = ____switch474 == "Left" -- 1950
			if ____cond474 then -- 1950
				props.inputManager:emitAxis("leftx", node.x / visualBound) -- 1954
				props.inputManager:emitAxis("lefty", node.y / visualBound) -- 1955
				break -- 1956
			end -- 1956
			____cond474 = ____cond474 or ____switch474 == "Right" -- 1956
			if ____cond474 then -- 1956
				props.inputManager:emitAxis("rightx", node.x / visualBound) -- 1958
				props.inputManager:emitAxis("righty", node.y / visualBound) -- 1959
				break -- 1960
			end -- 1960
		until true -- 1960
	end -- 1946
	local ____React_createElement_11 = React.createElement -- 1946
	local ____temp_9 = {style = {width = moveSize * 2, height = moveSize * 2}} -- 1946
	local ____React_createElement_result_10 = React.createElement( -- 1946
		"node", -- 1946
		{ -- 1946
			x = moveSize, -- 1946
			y = moveSize, -- 1946
			onTapFilter = function(touch) -- 1946
				local ____touch_7 = touch -- 1968
				local location = ____touch_7.location -- 1968
				if location.length > moveSize then -- 1968
					touch.enabled = false -- 1970
				end -- 1970
			end, -- 1967
			onTapBegan = function(touch) -- 1967
				if hat.current then -- 1967
					hat.current.opacity = 1 -- 1975
					updatePosition(hat.current, touch.location) -- 1976
				end -- 1976
			end, -- 1973
			onTapMoved = function(touch) -- 1973
				if hat.current then -- 1973
					hat.current.opacity = 1 -- 1981
					updatePosition(hat.current, touch.location) -- 1982
				end -- 1982
			end, -- 1979
			onTapped = function() -- 1979
				if hat.current then -- 1979
					hat.current.opacity = primaryOpacity -- 1987
					updatePosition(hat.current, Vec2.zero) -- 1988
				end -- 1988
			end -- 1985
		}, -- 1985
		React.createElement( -- 1985
			"draw-node", -- 1985
			{opacity = secondaryOpacity}, -- 1985
			React.createElement("dot-shape", {radius = moveSize, color = color}) -- 1985
		), -- 1985
		React.createElement( -- 1985
			"draw-node", -- 1985
			{ref = hat, opacity = primaryOpacity}, -- 1985
			React.createElement("dot-shape", {radius = hatSize, color = color}) -- 1985
		) -- 1985
	) -- 1985
	local ____props_noStickButton_8 -- 1999
	if props.noStickButton then -- 1999
		____props_noStickButton_8 = nil -- 1999
	else -- 1999
		____props_noStickButton_8 = React.createElement( -- 1999
			Button, -- 2000
			{ -- 2000
				buttonSize = buttonSize, -- 2000
				x = moveSize, -- 2000
				y = moveSize * 2 + buttonSize / 2 + 20, -- 2000
				text = stickType == "Left" and "LS" or "RS", -- 2000
				fontName = fontName, -- 2000
				color = color, -- 2000
				primaryOpacity = primaryOpacity, -- 2000
				onMount = function(node) -- 2000
					node:slot( -- 2009
						"TapBegan", -- 2009
						function() return props.inputManager:emitButtonDown(stickButton) end -- 2009
					) -- 2009
					node:slot( -- 2010
						"TapEnded", -- 2010
						function() return props.inputManager:emitButtonUp(stickButton) end -- 2010
					) -- 2010
				end -- 2008
			} -- 2008
		) -- 2008
	end -- 2008
	return ____React_createElement_11("align-node", ____temp_9, ____React_createElement_result_10, ____props_noStickButton_8) -- 1964
end -- 1931
function ____exports.ButtonPad(props) -- 2027
	local ____props_12 = props -- 2034
	local buttonSize = ____props_12.buttonSize -- 2034
	if buttonSize == nil then -- 2034
		buttonSize = 30 -- 2029
	end -- 2029
	local buttonPadding = ____props_12.buttonPadding -- 2029
	if buttonPadding == nil then -- 2029
		buttonPadding = 10 -- 2030
	end -- 2030
	local fontName = ____props_12.fontName -- 2030
	if fontName == nil then -- 2030
		fontName = "sarasa-mono-sc-regular" -- 2031
	end -- 2031
	local color = ____props_12.color -- 2031
	if color == nil then -- 2031
		color = 4294967295 -- 2032
	end -- 2032
	local primaryOpacity = ____props_12.primaryOpacity -- 2032
	if primaryOpacity == nil then -- 2032
		primaryOpacity = 0.3 -- 2033
	end -- 2033
	local width = buttonSize * 5 + buttonPadding * 3 / 2 -- 2035
	local height = buttonSize * 4 + buttonPadding -- 2036
	local function onMount(buttonName) -- 2037
		return function(node) -- 2038
			node:slot( -- 2039
				"TapBegan", -- 2039
				function() return props.inputManager:emitButtonDown(buttonName) end -- 2039
			) -- 2039
			node:slot( -- 2040
				"TapEnded", -- 2040
				function() return props.inputManager:emitButtonUp(buttonName) end -- 2040
			) -- 2040
		end -- 2038
	end -- 2037
	return React.createElement( -- 2043
		"align-node", -- 2043
		{style = {width = width, height = height}}, -- 2043
		React.createElement( -- 2043
			"node", -- 2043
			{x = (buttonSize + buttonPadding / 2) / 2 + width / 2, y = buttonSize + buttonPadding / 2 + height / 2}, -- 2043
			React.createElement( -- 2043
				Button, -- 2049
				{ -- 2049
					text = "X", -- 2049
					fontName = fontName, -- 2049
					color = color, -- 2049
					primaryOpacity = primaryOpacity, -- 2049
					buttonSize = buttonSize, -- 2049
					x = -buttonSize * 2 - buttonPadding, -- 2049
					onMount = onMount("x") -- 2049
				} -- 2049
			), -- 2049
			React.createElement( -- 2049
				Button, -- 2055
				{ -- 2055
					text = "Y", -- 2055
					fontName = fontName, -- 2055
					color = color, -- 2055
					primaryOpacity = primaryOpacity, -- 2055
					buttonSize = buttonSize, -- 2055
					onMount = onMount("y") -- 2055
				} -- 2055
			), -- 2055
			React.createElement( -- 2055
				Button, -- 2059
				{ -- 2059
					text = "A", -- 2059
					fontName = fontName, -- 2059
					color = color, -- 2059
					primaryOpacity = primaryOpacity, -- 2059
					buttonSize = buttonSize, -- 2059
					x = -buttonSize - buttonPadding / 2, -- 2059
					y = -buttonSize * 2 - buttonPadding, -- 2059
					onMount = onMount("a") -- 2059
				} -- 2059
			), -- 2059
			React.createElement( -- 2059
				Button, -- 2066
				{ -- 2066
					text = "B", -- 2066
					fontName = fontName, -- 2066
					color = color, -- 2066
					primaryOpacity = primaryOpacity, -- 2066
					buttonSize = buttonSize, -- 2066
					x = buttonSize + buttonPadding / 2, -- 2066
					y = -buttonSize * 2 - buttonPadding, -- 2066
					onMount = onMount("b") -- 2066
				} -- 2066
			) -- 2066
		) -- 2066
	) -- 2066
end -- 2027
function ____exports.CreateButtonPad(props) -- 2078
	return toNode(React.createElement( -- 2079
		____exports.ButtonPad, -- 2079
		__TS__ObjectAssign({}, props) -- 2079
	)) -- 2079
end -- 2078
function ____exports.ControlPad(props) -- 2092
	local ____props_13 = props -- 2098
	local buttonSize = ____props_13.buttonSize -- 2098
	if buttonSize == nil then -- 2098
		buttonSize = 35 -- 2094
	end -- 2094
	local fontName = ____props_13.fontName -- 2094
	if fontName == nil then -- 2094
		fontName = "sarasa-mono-sc-regular" -- 2095
	end -- 2095
	local color = ____props_13.color -- 2095
	if color == nil then -- 2095
		color = 4294967295 -- 2096
	end -- 2096
	local primaryOpacity = ____props_13.primaryOpacity -- 2096
	if primaryOpacity == nil then -- 2096
		primaryOpacity = 0.3 -- 2097
	end -- 2097
	local function Button(props) -- 2099
		local drawNode = reference() -- 2100
		return React.createElement( -- 2101
			"node", -- 2101
			__TS__ObjectAssign( -- 2101
				{}, -- 2101
				props, -- 2102
				{ -- 2102
					width = buttonSize * 2, -- 2102
					height = buttonSize, -- 2102
					onTapBegan = function() -- 2102
						if drawNode.current then -- 2102
							drawNode.current.opacity = 1 -- 2105
						end -- 2105
					end, -- 2103
					onTapEnded = function() -- 2103
						if drawNode.current then -- 2103
							drawNode.current.opacity = primaryOpacity -- 2110
						end -- 2110
					end -- 2108
				} -- 2108
			), -- 2108
			React.createElement( -- 2108
				"draw-node", -- 2108
				{ref = drawNode, x = buttonSize, y = buttonSize / 2, opacity = primaryOpacity}, -- 2108
				React.createElement("rect-shape", {width = buttonSize * 2, height = buttonSize, fillColor = color}) -- 2108
			), -- 2108
			React.createElement( -- 2108
				"label", -- 2108
				{ -- 2108
					x = buttonSize, -- 2108
					y = buttonSize / 2, -- 2108
					scaleX = 0.5, -- 2108
					scaleY = 0.5, -- 2108
					fontName = fontName, -- 2108
					fontSize = math.floor(buttonSize * 1.5), -- 2108
					color3 = color, -- 2108
					opacity = primaryOpacity + 0.2 -- 2108
				}, -- 2108
				props.text -- 2119
			) -- 2119
		) -- 2119
	end -- 2099
	local function onMount(buttonName) -- 2123
		return function(node) -- 2124
			node:slot( -- 2125
				"TapBegan", -- 2125
				function() return props.inputManager:emitButtonDown(buttonName) end -- 2125
			) -- 2125
			node:slot( -- 2126
				"TapEnded", -- 2126
				function() return props.inputManager:emitButtonUp(buttonName) end -- 2126
			) -- 2126
		end -- 2124
	end -- 2123
	return React.createElement( -- 2129
		"align-node", -- 2129
		{style = {minWidth = buttonSize * 4 + 20, justifyContent = "space-between", flexDirection = "row"}}, -- 2129
		React.createElement( -- 2129
			"align-node", -- 2129
			{style = {width = buttonSize * 2, height = buttonSize}}, -- 2129
			React.createElement( -- 2129
				Button, -- 2132
				{ -- 2132
					text = "Start", -- 2132
					x = buttonSize, -- 2132
					y = buttonSize / 2, -- 2132
					onMount = onMount("start") -- 2132
				} -- 2132
			) -- 2132
		), -- 2132
		React.createElement( -- 2132
			"align-node", -- 2132
			{style = {width = buttonSize * 2, height = buttonSize}}, -- 2132
			React.createElement( -- 2132
				Button, -- 2138
				{ -- 2138
					text = "Back", -- 2138
					x = buttonSize, -- 2138
					y = buttonSize / 2, -- 2138
					onMount = onMount("back") -- 2138
				} -- 2138
			) -- 2138
		) -- 2138
	) -- 2138
end -- 2092
function ____exports.CreateControlPad(props) -- 2147
	return toNode(React.createElement( -- 2148
		____exports.ControlPad, -- 2148
		__TS__ObjectAssign({}, props) -- 2148
	)) -- 2148
end -- 2147
function ____exports.TriggerPad(props) -- 2162
	local ____props_14 = props -- 2168
	local buttonSize = ____props_14.buttonSize -- 2168
	if buttonSize == nil then -- 2168
		buttonSize = 35 -- 2164
	end -- 2164
	local fontName = ____props_14.fontName -- 2164
	if fontName == nil then -- 2164
		fontName = "sarasa-mono-sc-regular" -- 2165
	end -- 2165
	local color = ____props_14.color -- 2165
	if color == nil then -- 2165
		color = 4294967295 -- 2166
	end -- 2166
	local primaryOpacity = ____props_14.primaryOpacity -- 2166
	if primaryOpacity == nil then -- 2166
		primaryOpacity = 0.3 -- 2167
	end -- 2167
	local function Button(props) -- 2169
		local drawNode = reference() -- 2170
		return React.createElement( -- 2171
			"node", -- 2171
			__TS__ObjectAssign( -- 2171
				{}, -- 2171
				props, -- 2172
				{ -- 2172
					width = buttonSize * 2, -- 2172
					height = buttonSize, -- 2172
					onTapBegan = function() -- 2172
						if drawNode.current then -- 2172
							drawNode.current.opacity = 1 -- 2175
						end -- 2175
					end, -- 2173
					onTapEnded = function() -- 2173
						if drawNode.current then -- 2173
							drawNode.current.opacity = primaryOpacity -- 2180
						end -- 2180
					end -- 2178
				} -- 2178
			), -- 2178
			React.createElement( -- 2178
				"draw-node", -- 2178
				{ref = drawNode, x = buttonSize, y = buttonSize / 2, opacity = primaryOpacity}, -- 2178
				React.createElement("rect-shape", {width = buttonSize * 2, height = buttonSize, fillColor = color}) -- 2178
			), -- 2178
			React.createElement( -- 2178
				"label", -- 2178
				{ -- 2178
					x = buttonSize, -- 2178
					y = buttonSize / 2, -- 2178
					scaleX = 0.5, -- 2178
					scaleY = 0.5, -- 2178
					fontName = fontName, -- 2178
					fontSize = math.floor(buttonSize * 1.5), -- 2178
					color3 = color, -- 2178
					opacity = primaryOpacity + 0.2 -- 2178
				}, -- 2178
				props.text -- 2188
			) -- 2188
		) -- 2188
	end -- 2169
	local function onMountAxis(axisName) -- 2192
		return function(node) -- 2193
			node:slot( -- 2194
				"TapBegan", -- 2194
				function() return props.inputManager:emitAxis(axisName, 1, 0) end -- 2194
			) -- 2194
			node:slot( -- 2195
				"TapEnded", -- 2195
				function() return props.inputManager:emitAxis(axisName, 0, 0) end -- 2195
			) -- 2195
		end -- 2193
	end -- 2192
	local function onMountButton(buttonName) -- 2198
		return function(node) -- 2199
			node:slot( -- 2200
				"TapBegan", -- 2200
				function() return props.inputManager:emitButtonDown(buttonName, 0) end -- 2200
			) -- 2200
			node:slot( -- 2201
				"TapEnded", -- 2201
				function() return props.inputManager:emitButtonUp(buttonName, 0) end -- 2201
			) -- 2201
		end -- 2199
	end -- 2198
	local ____React_createElement_24 = React.createElement -- 2198
	local ____temp_22 = {style = {minWidth = buttonSize * 4 + 20, justifyContent = "space-between", flexDirection = "row"}} -- 2198
	local ____React_createElement_18 = React.createElement -- 2198
	local ____temp_16 = {style = {width = buttonSize * 4 + 10, height = buttonSize}} -- 2198
	local ____React_createElement_result_17 = React.createElement( -- 2198
		Button, -- 2207
		{ -- 2207
			text = "LT", -- 2207
			x = buttonSize, -- 2207
			y = buttonSize / 2, -- 2207
			onMount = onMountAxis("lefttrigger") -- 2207
		} -- 2207
	) -- 2207
	local ____props_noShoulder_15 -- 2211
	if props.noShoulder then -- 2211
		____props_noShoulder_15 = nil -- 2211
	else -- 2211
		____props_noShoulder_15 = React.createElement( -- 2211
			Button, -- 2212
			{ -- 2212
				text = "LB", -- 2212
				x = buttonSize * 3 + 10, -- 2212
				y = buttonSize / 2, -- 2212
				onMount = onMountButton("leftshoulder") -- 2212
			} -- 2212
		) -- 2212
	end -- 2212
	local ____React_createElement_18_result_23 = ____React_createElement_18("align-node", ____temp_16, ____React_createElement_result_17, ____props_noShoulder_15) -- 2212
	local ____React_createElement_21 = React.createElement -- 2212
	local ____temp_20 = {style = {width = buttonSize * 4 + 10, height = buttonSize}} -- 2212
	local ____props_noShoulder_19 -- 2219
	if props.noShoulder then -- 2219
		____props_noShoulder_19 = nil -- 2219
	else -- 2219
		____props_noShoulder_19 = React.createElement( -- 2219
			Button, -- 2220
			{ -- 2220
				text = "RB", -- 2220
				x = buttonSize, -- 2220
				y = buttonSize / 2, -- 2220
				onMount = onMountButton("rightshoulder") -- 2220
			} -- 2220
		) -- 2220
	end -- 2220
	return ____React_createElement_24( -- 2204
		"align-node", -- 2204
		____temp_22, -- 2204
		____React_createElement_18_result_23, -- 2204
		____React_createElement_21( -- 2204
			"align-node", -- 2204
			____temp_20, -- 2204
			____props_noShoulder_19, -- 2204
			React.createElement( -- 2204
				Button, -- 2225
				{ -- 2225
					text = "RT", -- 2225
					x = buttonSize * 3 + 10, -- 2225
					y = buttonSize / 2, -- 2225
					onMount = onMountAxis("righttrigger") -- 2225
				} -- 2225
			) -- 2225
		) -- 2225
	) -- 2225
end -- 2162
function ____exports.CreateTriggerPad(props) -- 2234
	return toNode(React.createElement( -- 2235
		____exports.TriggerPad, -- 2235
		__TS__ObjectAssign({}, props) -- 2235
	)) -- 2235
end -- 2234
function ____exports.GamePad(props) -- 2255
	local ____props_25 = props -- 2256
	local color = ____props_25.color -- 2256
	local primaryOpacity = ____props_25.primaryOpacity -- 2256
	local secondaryOpacity = ____props_25.secondaryOpacity -- 2256
	local inputManager = ____props_25.inputManager -- 2256
	local ____React_createElement_41 = React.createElement -- 2256
	local ____temp_39 = {style = {flexDirection = "column-reverse"}, windowRoot = true} -- 2256
	local ____React_createElement_36 = React.createElement -- 2256
	local ____temp_34 = {style = {margin = 20, justifyContent = "space-between", flexDirection = "row", alignItems = "flex-end"}} -- 2256
	local ____React_createElement_29 = React.createElement -- 2256
	local ____temp_28 = {style = {justifyContent = "space-between", flexDirection = "row", alignItems = "flex-end"}} -- 2256
	local ____props_noDPad_26 -- 2270
	if props.noDPad then -- 2270
		____props_noDPad_26 = nil -- 2270
	else -- 2270
		____props_noDPad_26 = React.createElement(____exports.DPad, {color = color, primaryOpacity = primaryOpacity, inputManager = inputManager}) -- 2270
	end -- 2270
	local ____props_noLeftStick_27 -- 2277
	if props.noLeftStick then -- 2277
		____props_noLeftStick_27 = nil -- 2277
	else -- 2277
		____props_noLeftStick_27 = React.createElement( -- 2277
			React.Fragment, -- 2277
			nil, -- 2277
			React.createElement("align-node", {style = {width = 10}}), -- 2277
			React.createElement(____exports.JoyStick, { -- 2277
				stickType = "Left", -- 2277
				color = color, -- 2277
				primaryOpacity = primaryOpacity, -- 2277
				secondaryOpacity = secondaryOpacity, -- 2277
				inputManager = inputManager, -- 2277
				noStickButton = props.noStickButton -- 2277
			}) -- 2277
		) -- 2277
	end -- 2277
	local ____React_createElement_29_result_35 = ____React_createElement_29("align-node", ____temp_28, ____props_noDPad_26, ____props_noLeftStick_27) -- 2277
	local ____React_createElement_33 = React.createElement -- 2277
	local ____temp_32 = {style = {justifyContent = "space-between", flexDirection = "row", alignItems = "flex-end"}} -- 2277
	local ____props_noRightStick_30 -- 2294
	if props.noRightStick then -- 2294
		____props_noRightStick_30 = nil -- 2294
	else -- 2294
		____props_noRightStick_30 = React.createElement( -- 2294
			React.Fragment, -- 2294
			nil, -- 2294
			React.createElement(____exports.JoyStick, { -- 2294
				stickType = "Right", -- 2294
				color = color, -- 2294
				primaryOpacity = primaryOpacity, -- 2294
				secondaryOpacity = secondaryOpacity, -- 2294
				inputManager = inputManager, -- 2294
				noStickButton = props.noStickButton -- 2294
			}), -- 2294
			React.createElement("align-node", {style = {width = 10}}) -- 2294
		) -- 2294
	end -- 2294
	local ____props_noButtonPad_31 -- 2305
	if props.noButtonPad then -- 2305
		____props_noButtonPad_31 = nil -- 2305
	else -- 2305
		____props_noButtonPad_31 = React.createElement(____exports.ButtonPad, {color = color, primaryOpacity = primaryOpacity, inputManager = inputManager}) -- 2305
	end -- 2305
	local ____React_createElement_36_result_40 = ____React_createElement_36( -- 2305
		"align-node", -- 2305
		____temp_34, -- 2305
		____React_createElement_29_result_35, -- 2305
		____React_createElement_33("align-node", ____temp_32, ____props_noRightStick_30, ____props_noButtonPad_31) -- 2305
	) -- 2305
	local ____props_noTriggerPad_37 -- 2314
	if props.noTriggerPad then -- 2314
		____props_noTriggerPad_37 = nil -- 2314
	else -- 2314
		____props_noTriggerPad_37 = React.createElement( -- 2314
			"align-node", -- 2314
			{style = {paddingLeft = 20, paddingRight = 20, paddingTop = 20}}, -- 2314
			React.createElement(____exports.TriggerPad, {color = color, noShoulder = props.noShoulder, primaryOpacity = primaryOpacity, inputManager = inputManager}) -- 2314
		) -- 2314
	end -- 2314
	local ____props_noControlPad_38 -- 2324
	if props.noControlPad then -- 2324
		____props_noControlPad_38 = nil -- 2324
	else -- 2324
		____props_noControlPad_38 = React.createElement( -- 2324
			"align-node", -- 2324
			{style = {paddingLeft = 20, paddingRight = 20}}, -- 2324
			React.createElement(____exports.ControlPad, {color = color, primaryOpacity = primaryOpacity, inputManager = inputManager}) -- 2324
		) -- 2324
	end -- 2324
	return ____React_createElement_41( -- 2257
		"align-node", -- 2257
		____temp_39, -- 2257
		____React_createElement_36_result_40, -- 2257
		____props_noTriggerPad_37, -- 2257
		____props_noControlPad_38 -- 2257
	) -- 2257
end -- 2255
function ____exports.CreateGamePad(props) -- 2337
	return toNode(React.createElement( -- 2338
		____exports.GamePad, -- 2338
		__TS__ObjectAssign({}, props) -- 2338
	)) -- 2338
end -- 2337
return ____exports -- 2337