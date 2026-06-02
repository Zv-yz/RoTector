--!nocheck
--!nolint LocalUnused

--// Imports
local FileSystem, Process, Serde, DateTime = require("@lune/fs"), require("@lune/process"), require("@lune/serde"), require("@lune/datetime")

--// Variables
local Config = Serde.decode("json", FileSystem.readFile("config.json"))
local Strings = {
	["%%__BUNDLE%.Version%%"] = function(Info)
		return "local Version = \"" .. Info.Version .. "\""
	end,

	["%%__BUNDLE%.Build%%"] = function(Info)
		return Info.Build or ""
	end,
}

--// Build
for _, Solution in ipairs(Config.Builds) do
	local Proc = Process.exec("darklua", {
		"process",
		Solution.Input,
		Solution.Output,
		"-c",
		Solution.DLConfig,
	})

	if not Proc.ok then
		warn("[Bundler] Failed to bundle:", Proc.stderr)
		error()
	end

	local Template = FileSystem.readFile(Config.Template)
	local Build = FileSystem.readFile(Solution.Output)
	local Info = { Build = Build, Version = Config.Version }

	for Pattern, Callback in pairs(Strings) do
		Template = Template:gsub(Pattern, function()
			return Callback(Info)
		end)
	end

	FileSystem.writeFile(Solution.Output, Template)
end