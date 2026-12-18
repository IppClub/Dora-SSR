local record CaptureClass
	type API = CaptureClass
	record AudioSession
		userdata
		read: function(self: AudioSession): string, string | nil
		close: function(self: AudioSession)
	end
	audioDevices: function(): {string}
	openAudio: function(rate?: integer, channels?: integer, name?: string): AudioSession
	record Device
		id: integer
		name: string
		position: string
	end
	record VideoSession
		userdata
		read: function(self: VideoSession): string | nil, integer | string, integer | nil, integer | nil
		close: function(self: VideoSession)
	end
	videoDevices: function(): {Device} | nil, string | nil
	openVideo: function(selector?: string | integer): VideoSession | nil, string | nil
end

local api: CaptureClass
return api
