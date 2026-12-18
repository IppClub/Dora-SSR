local record CryptoClass
	type API = CryptoClass
	hmacSha256: function(key: string, bytes: string): string
end

local api: CryptoClass
return api
