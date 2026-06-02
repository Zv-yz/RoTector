local TweenService = game:GetService("TweenService")
local Notification = {}

local Utils = require("@Utils")
local Components = {
	Icon = require("@Components/Icon"),
	Label = require("@Components/Label")
}

Notification.__index = Notification

-- [[ Template ]] --
local Template = Utils:New("Frame", {
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BackgroundTransparency = 1,

	Size = UDim2.fromOffset(250, 0),
	Name = "Template"
})

local NotificationFrame = Utils:New("Frame", {
	AutomaticSize = Enum.AutomaticSize.Y,

	BackgroundColor3 = Color3.fromRGB(24, 24, 24),
	BackgroundTransparency = 0.15,

	Position = UDim2.new(1, 20, 0, 20),
	--Position = UDim2.new(-1, -20, 0, 0),
	Size = UDim2.new(0, 250, 0, 50),

	Name = "Notification",
	Parent = Template
})

local IgnoreFolder = Utils:New("Folder", { Parent = NotificationFrame, Name = "Ignore" })
local ComponentsFrame = Utils:New("Frame", {
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,

	Size = UDim2.new(1, -58, 1, 0),
	LayoutOrder = 1,

	Name = "Components",
	Parent = NotificationFrame
})

local IconLabel = Components.Icon("Label", {
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.9,

	Size = UDim2.new(0, 35, 0, 35),
	Name = "Icon",
	Parent = NotificationFrame
})

Components.Icon("Button", { Parent = IgnoreFolder, Name = "Close" })
Components.Label({
	Text = "Title",
	Font = Enum.Font.GothamBold,

	TextSize = 14,
	Size = UDim2.new(1, 0, 0, 5),

	Name = "Title",
	Parent = ComponentsFrame
})

Components.Label({
	Text = "Description",
	Font = Enum.Font.GothamMedium,

	TextSize = 12,
	Size = UDim2.new(1, 0, 0, 15),
	LayoutOrder = 1,

	Name = "Description",
	Parent = ComponentsFrame
})

Utils:New("UICorner", {
	CornerRadius = UDim.new(1, 0),
	Parent = IconLabel
})

Utils:New("UIListLayout", {
	Padding = UDim.new(0, 1),
	SortOrder = Enum.SortOrder.LayoutOrder,

	Parent = ComponentsFrame
})

Utils:New("UIPadding", {
	PaddingBottom = UDim.new(0, 10),
	PaddingTop = UDim.new(0, 10),

	Parent = ComponentsFrame
})

Utils:New("UIStroke", {
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	Color = Color3.fromRGB(62, 62, 62),

	Thickness = 1.2,
	Parent = NotificationFrame
})

Utils:New("UICorner", {
	CornerRadius = UDim.new(0, 10),
	Parent = NotificationFrame
})

Utils:New("UIListLayout", {
	Padding = UDim.new(0, 8),

	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,

	SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Center,

	Parent = NotificationFrame
})

-- [[ UI ]] --
local UI = Utils:New("ScreenGui", {
	DisplayOrder = 69_420_67,
	ResetOnSpawn = false,

	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Name = Utils:Generate(math.random(12, 30))
})

local Holder = Utils:New("Frame", {
	AnchorPoint = Vector2.new(1, 0),

	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BackgroundTransparency = 1,

	BorderColor3 = Color3.fromRGB(0, 0, 0),
	Position = UDim2.fromScale(1, 0),
	Size = UDim2.new(0, 100, 1, 0),

	Name = "Holder",
	Parent = UI,
})

Utils:New("UIListLayout", {
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	SortOrder = Enum.SortOrder.LayoutOrder,

	Padding = UDim.new(0, 10),
	Parent = Holder
})

Utils:New("UIPadding", {
	PaddingTop = UDim.new(0, 10),
	PaddingBottom = UDim.new(0, 10),

	PaddingLeft = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 10),

	Parent = Holder
})

local SetProperty = function(Object: Instance, Property: string, Value: any)
	if Value == nil then
		return
	end

	Object[Property] = Value
end

local Tween = function(Object: Instance, Info, Properties)
	for Property, Value in pairs(Properties) do
		if typeof(Value) == "boolean" then
			table.remove(Properties, table.find(Properties, Property))
			task.delay(0.5, function()
				SetProperty(Object, Property, Value)
			end)
		end
	end

	local Result = TweenService:Create(Object, TweenInfo.new(table.unpack(Info)), Properties)
	Result:Play()

	return Result
end

local MultiTween = function(Info: { [string]: any }, Properties: { [Instance]: { [string]: any } })
	for Object, Properties in pairs(Properties) do
		pcall(Tween, Object, Info, Properties)
	end
end

function Notification.New()
	local self = {}

	self.UI = UI:Clone()
	self.Template = Template

	self.Holder = self.UI.Holder
	self.Order = 0

	for _, Item in ipairs(self.UI:GetDescendants()) do
		Item.Name = Utils:Generate(math.random(12, 30))
	end

	return setmetatable(self, Notification)
end

function Notification:Create(Configuration)
	self.Order -= 1

	local Sizer = self.Template:Clone()
	local Notification = Sizer.Notification
	local Properties = {
		[Sizer] = { Parent = self.Holder, LayoutOrder = self.Order, ZIndex = -self.Order },
		[Notification] = { BackgroundColor3 = self.BackgroundColor, Visible = false, ZIndex = -self.Order },
		[Notification.Components.Title] = { TextColor3 = self.TitleColor, Text = Configuration.Title },
		[Notification.Components.Description] = { TextColor3 = self.DescriptionColor, Text = Configuration.Description },
		[Notification.Icon] = { Image = Configuration.Image, BackgroundColor3 = Color3.fromRGB(255, 255, 255) }
	}

	for Object, Props in pairs(Properties) do
		for Property, Value in pairs(Props) do
			SetProperty(Object, Property, Value)
		end
	end

	if not Configuration.Image then
		Notification.Icon.Visible = false
		Notification.Components.Size = UDim2.new(1, -30, 1, 0)
	end

	local Destroyed = false
	local OriginalSize = Notification.AbsoluteSize
	local Components = {
		Self = Notification.Components,
		Icon = Notification.Icon,
		UIStroke = Notification.UIStroke,
	}

	local function Animate(Shown: boolean)
		local Size = UDim2.fromOffset(OriginalSize.X, OriginalSize.Y)
		Tween(Sizer, { 0.5, Enum.EasingStyle.Quint }, { Size = (Shown and Size) or UDim2.fromOffset(250, 0) })

		return {
			[Components.Self] = { Visible = Shown },
			[Components.Icon] = { ImageTransparency = (Shown and 0) or 1, BackgroundTransparency = (Shown and 0.9) or 1 },
			[Components.UIStroke] = { Transparency = (Shown and 0) or 1 },
			[Notification] = {
				Size = Size, 
				BackgroundTransparency = (Shown and 0.15) or 1,
				Position = (Shown and UDim2.fromOffset(0, 0)) or (UDim2.new(0, 0, 0, 20) + UDim2.new(1, 20, 0, 0))
			}
		}
	end

	local function Remove()
		if Destroyed then
			return
		end

		Destroyed = true
		MultiTween({ 0.75, Enum.EasingStyle.Quint }, Animate(false))
		task.wait(0.6)
		Sizer:Destroy()
	end

	Notification.Ignore.Close.MouseButton1Click:Connect(Remove)
	Notification.AutomaticSize = Enum.AutomaticSize.None

	MultiTween({ 0, Enum.EasingStyle.Quint }, Animate(false)); task.wait()
	MultiTween({ 0.75, Enum.EasingStyle.Quint }, Animate(true))

	Notification.Visible = true

	task.delay(Configuration.Duration or 5, function()
		Remove()
	end)

	Sizer.Name = Utils:Generate(math.random(12, 30))

	for _, Item in ipairs(Sizer:GetDescendants()) do
		Item.Name = Utils:Generate(math.random(12, 30))
	end
end

return Notification.New()