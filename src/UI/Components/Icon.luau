local Enums = {
	Color = "TextColor"
}

local Utils = require("@Utils")
local Templates = {
	Button = Utils:New("ImageButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0)
	}),

	Label = Utils:New("ImageLabel", {
		BackgroundTransparency = 0.8,
	}),
}

return function(Class: "Button" | "Label", Properties: {[string]: any}?): ImageButton | ImageLabel
	assert(Class, string.format("[RoTector/Components/Icon] #1 argument is missing"))
	assert(Templates[Class], string.format("[RoTector/Components/Icon] Class %s not valid", tostring(Class)))

	local Template = Templates[Class]:Clone()
	local Props = Properties or {}

	for Key, Value in pairs(Props) do
		if rawequal(Key, "Parent") then
			continue
		end

		local Prop = Enums[Key] or Key
		Template[Prop] = Value
	end

	if Props["Parent"] then
		Template.Parent = Props["Parent"]
	end

	return Template
end