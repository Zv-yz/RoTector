local HttpClient = {}
local HttpService = game:GetService("HttpService")

HttpClient.__index = HttpClient
HttpClient.ApiUrl = "https://roscoe.rotector.com"

function HttpClient.New()
	return setmetatable({
		MaxRetries = 3,
		RetryAfter = 10,
		DelayPerRequest = 0.75
	}, HttpClient)
end

function HttpClient:Request(Endpoint: string, Body: {[any]: any}?, DoRetry: boolean?)
	local IsPost = typeof(Body) == "table"
	local UUID = HttpService:GenerateGUID(false)
	local MaxRetries = DoRetry ~= false and self.MaxRetries or 1

	local Attempts = 0
	local LastSuccess, LastResponse

	local Data = {
		Url = self.ApiUrl .. Endpoint,
		Method = IsPost and "POST" or "GET",

		Headers = {
			["Content-Type"] = "application/json"
		}
	}

	if API_KEY then
		Data.Headers["X-Auth-Token"] = API_KEY
	end

	if IsPost then
		Data.Body = HttpService:JSONEncode(Body)
	end

	repeat
		LastSuccess, LastResponse = pcall(function()
			return request(Data)
		end)

		if LastSuccess and LastResponse then
			if LastResponse.StatusCode == 429 then
				local Retry = tonumber(LastResponse.Headers["Retry-After"]) or self.RetryAfter

				warn(string.format("[RoTector] Request (%s) rate limited, waiting %ds.", UUID, Retry))
				task.wait(Retry)

				continue
			end

			if LastResponse.Success then
				break
			end
		end

		Attempts += 1
		warn(string.format("[RoTector] Request (%s) attempt #%d failed, trying again.", UUID, Attempts))

		if Attempts < MaxRetries then
			task.wait(Attempts * self.DelayPerRequest)
		end
	until Attempts >= MaxRetries

	if not LastSuccess then
		warn(string.format("[RoTector] Request (%s) failed: %s", UUID, tostring(LastResponse)))
		return nil
	end

	if not LastResponse then
		warn(string.format("[RoTector] Request (%s) returned no response", UUID))
		return nil
	end

	if not LastResponse.Success then
		warn(string.format("[RoTector] Request (%s) failed with status code %s: %s", UUID, LastResponse.StatusCode, LastResponse.StatusMessage))
		return nil
	end

	local Success, Decoded = pcall(function()
		return HttpService:JSONDecode(LastResponse.Body)
	end)

	if not Success then
		warn(string.format("Request (%s) Invalid JSON response: %s", UUID, tostring(Decoded)))
		return nil
	end

	return Decoded
end

return HttpClient.New()