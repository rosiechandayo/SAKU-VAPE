repeat task.wait() until game:IsLoaded()

-- why do exploits fail to implement anything correctly? Is it really that hard?
if identifyexecutor then
	if table.find({'Argon', 'Wave'}, ({identifyexecutor()})[1]) then
		getgenv().setthreadidentity = nil
	end
end

local vape
local rawLoadstring = loadstring
local loadstring = function(...)
	local res, err = loadstring(...)
	if err and vape then
		vape:CreateNotification('Vape', 'Failed to load : '..err, 30, 'alert')
	end
	return res
end
local queue_on_teleport = queue_on_teleport or function() end
local isfile = isfile or function(file)
	local suc, res = pcall(function()
		return readfile(file)
	end)
	return suc and res ~= nil and res ~= ''
end
local cloneref = cloneref or function(obj)
	return obj
end
local playersService = cloneref(game:GetService('Players'))

local function downloadFile(path, func)
	if not isfile(path) then
		local suc, res = pcall(function()
			return game:HttpGet('https://raw.githubusercontent.com/rosiechandayo/SAKU-VAPE/'..readfile('sakuvape/profiles/commit.txt')..'/'..select(1, path:gsub('sakuvape/', '')), true)
		end)
		if not suc or res == '404: Not Found' then
			error(res)
		end
		if path:find('.lua') then
			res = '--This watermark is used to delete the file if its cached, remove it to make the file persist after vape updates.\n'..res
		end
		writefile(path, res)
	end
	return (func or readfile)(path)
end

local function finishLoading()
	vape.Init = nil
	vape:Load()
	task.spawn(function()
		repeat
			vape:Save()
			task.wait(10)
		until not vape.Loaded
	end)

	local teleportedServers
	vape:Clean(playersService.LocalPlayer.OnTeleport:Connect(function()
		if (not teleportedServers) and (not shared.VapeIndependent) then
			teleportedServers = true
			local teleportScript = [[
				shared.vapereload = true
				if shared.VapeDeveloper then
					loadstring(readfile('sakuvape/loader.lua'), 'loader')()
				else
					loadstring(game:HttpGet('https://raw.githubusercontent.com/rosiechandayo/SAKU-VAPE/'..readfile('sakuvape/profiles/commit.txt')..'/loader.lua', true), 'loader')()
				end
			]]
			if shared.VapeDeveloper then
				teleportScript = 'shared.VapeDeveloper = true\n'..teleportScript
			end
			if shared.VapeCustomProfile then
				teleportScript = 'shared.VapeCustomProfile = "'..shared.VapeCustomProfile..'"\n'..teleportScript
			end
			vape:Save()
			queue_on_teleport(teleportScript)
		end
	end))

	if not shared.vapereload then
		if not vape.Categories then return end
		if vape.Categories.Main.Options['GUI bind indicator'].Enabled then
			local bindText = vape.VapeButton and 'Press the button in the top right to open GUI'
				or (vape.Keybind and 'Press '..table.concat(vape.Keybind, ' + '):upper()..' to open GUI'
				or 'Press the GUI bind to open GUI')
			vape:CreateNotification('Finished Loading', bindText, 5)
		end
	end
end

if not isfile('sakuvape/profiles/gui.txt') then
	writefile('sakuvape/profiles/gui.txt', 'new')
end
local gui = readfile('sakuvape/profiles/gui.txt')

if not isfolder('sakuvape/assets/'..gui) then
	makefolder('sakuvape/assets/'..gui)
end
vape = loadstring(downloadFile('sakuvape/guis/'..gui..'.lua'), 'gui')()
shared.vape = vape

if not shared.VapeIndependent then
	loadstring(downloadFile('sakuvape/games/universal.lua'), 'universal')()
	pcall(function()
		local path = 'sakuvape/games/'..game.PlaceId..'.lua'
		local content
		if isfile(path) then
			content = readfile(path)
		elseif not shared.VapeDeveloper then
			content = downloadFile(path)
		else
			return
		end
		local chunk = rawLoadstring(content, tostring(game.PlaceId))
		if not chunk then return end
		chunk()
	end)
	finishLoading()
else
	vape.Init = finishLoading
	return vape
end