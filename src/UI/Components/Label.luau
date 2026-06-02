local Utils = require("@Utils")
local Template = Utils:New("TextLabel", {
	RichText = true,
	Text = "",

	TextColor3 = Color3.new(1, 1, 1),
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,

	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1
})

return function(Properties: {[string]: any}?): TextLabel
	local Label = Template:Clone()
	local Props = Properties or {}

	for Key, Value in pairs(Props) do
		if rawequal(Key, "Parent") then
			continue
		end

		Label[Key] = Value
	end

	if Props["Parent"] then
		Label.Parent = Props["Parent"]
	end

	return Label
end