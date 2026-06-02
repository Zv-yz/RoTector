local Utils = {}

function Utils.New(self, Class: string, Properties: {[string]: any}?): Instance
	local Object, Props = Instance.new(Class), Properties or {}

	for Key, Value in pairs(Props) do
		if rawequal(Key, "Parent") then
			continue
		end

		Object[Key] = Value
	end

	if Props["Parent"] then
		Object["Parent"] = Props["Parent"]
	end

	return Object
end

function Utils.Generate(self, Amount: number?)
	local Array = {}

	for _ = 1, Amount or 12 do
		table.insert(Array, string.char(math.random(1, 255)))
	end

	return table.concat(Array)
end

return Utils