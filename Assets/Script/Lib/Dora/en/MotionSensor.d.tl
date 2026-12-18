local record MotionSensorClass
	type API = MotionSensorClass
	record Session
		userdata
		read: function(self: Session): number | nil, number | string, number | nil, integer | nil
		close: function(self: Session)
	end
	open: function(kind: string): Session | nil, string | nil
end

local api: MotionSensorClass
return api
