-- Zero-gap full-height 48px Veshell-style window tab strip for Umbriel.
-- Subscribes to Umbriel's workspaces + windows event streams and renders
-- flush full-height tabs for the active workspace on this output.

local workspaces = {}
local windows = {}
local hoveredId: string? = nil
local hoveredCloseId: string? = nil

local function activeWorkspaceId(): string?
	local myOutput = barWidget.outputName()
	for _, ws in ipairs(workspaces) do
		if type(ws) == "table" and ws.active == true then
			if myOutput == nil or myOutput == "" or ws.output == myOutput then
				return ws.id
			end
		end
	end
	return nil
end

local function activeWindows()
	local myOutput = barWidget.outputName()
	local activeWs = activeWorkspaceId()
	local list = {}
	for _, win in ipairs(windows) do
		if type(win) == "table" and win.id ~= nil and win.id ~= "" then
			local inScratchpad = win.scratchpad ~= nil and win.scratchpad ~= ""
			local sameOutput = myOutput == nil or myOutput == "" or win.output == myOutput
			local sameWs = activeWs ~= nil and win.workspace == activeWs
			if not inScratchpad and sameOutput and sameWs then
				table.insert(list, win)
			end
		end
	end
	table.sort(list, function(a, b)
		local ca = (a.column ~= nil and a.column >= 0) and a.column or 9999
		local cb = (b.column ~= nil and b.column >= 0) and b.column or 9999
		if ca ~= cb then
			return ca < cb
		end
		local ra = a.row or 0
		local rb = b.row or 0
		if ra ~= rb then
			return ra < rb
		end
		local xa = a.x or 0
		local xb = b.x or 0
		if xa ~= xb then
			return xa < xb
		end
		return tostring(a.id) < tostring(b.id)
	end)
	return list
end

local function renderTaskbar()
	local tabs = {}
	for _, win in ipairs(activeWindows()) do
		local id = tostring(win.id)
		local isFocused = win.active == true or win.focused == true
		local isUrgent = win.urgent == true
		local isHovered = hoveredId == id
		local isCloseHovered = hoveredCloseId == id

		local tabFill = "surface/0"
		local accentFill = "surface/0"
		local textColor = "on_surface/0.75"

		if isFocused then
			tabFill = "surface_container_high"
			accentFill = "primary"
			textColor = "on_surface"
		elseif isUrgent then
			tabFill = "error/0.2"
			accentFill = "error"
			textColor = "error"
		elseif isHovered then
			tabFill = "on_surface/0.1"
			textColor = "on_surface"
		end

		local title = (win.title ~= nil and win.title ~= "") and tostring(win.title)
			or (win.app_id ~= nil and win.app_id ~= "") and tostring(win.app_id)
			or "Window"

		local iconPath = (win.app_id ~= nil and win.app_id ~= "") and noctalia.appIconPath(win.app_id, 20) or nil
		local iconNode = if iconPath ~= nil and iconPath ~= ""
			then ui.image({
				path = iconPath,
				width = 20,
				height = 20,
				fit = "contain",
			})
			else ui.glyph({
				name = "app-window",
				size = 18,
				color = textColor,
			})

		local contentChildren = {
			iconNode,
			ui.label({
				text = title,
				fontSize = 13,
				fontWeight = if isFocused then "medium" else "regular",
				color = textColor,
				maxWidth = 170,
				maxLines = 1,
			}),
		}

		if isFocused or isHovered then
			table.insert(
				contentChildren,
				ui.row({
					key = "close:" .. id,
					width = 22,
					height = 22,
					align = "center",
					justify = "center",
					fill = if isCloseHovered then "on_surface/0.15" else "surface/0",
					radius = 0,
					onClick = function()
						noctalia.umbriel.action({ action = "window-close", window = id })
					end,
					onHover = function(state)
						if state == "true" then
							hoveredCloseId = id
						elseif hoveredCloseId == id then
							hoveredCloseId = nil
						end
						renderTaskbar()
					end,
				}, {
					ui.glyph({
						name = "x",
						size = 13,
						color = if isCloseHovered then "on_surface" else "on_surface/0.65",
					}),
				})
			)
		end

		table.insert(
			tabs,
			ui.column({
				key = id,
				height = 48,
				gap = 0,
				fill = tabFill,
				radius = 0,
				onClick = function()
					noctalia.umbriel.action({ action = "window-focus", window = id })
				end,
				onHover = function(state)
					if state == "true" then
						hoveredId = id
					elseif hoveredId == id then
						hoveredId = nil
					end
					renderTaskbar()
				end,
			}, {
				ui.row({
					height = 45,
					gap = 8,
					paddingH = 12,
					align = "center",
				}, contentChildren),
				ui.box({
					height = 3,
					fill = accentFill,
					radius = 0,
				}),
			})
		)
	end

	barWidget.render(ui.row({
		gap = 0,
		height = 48,
	}, tabs))
end

noctalia.compositor.subscribe({ events = { "workspaces", "windows" } }, function(event, data)
	if event == "workspaces" and type(data) == "table" then
		workspaces = data
		renderTaskbar()
	elseif event == "windows" and type(data) == "table" then
		windows = data
		renderTaskbar()
	elseif event == "reset" then
		workspaces = {}
		windows = {}
		hoveredId = nil
		hoveredCloseId = nil
		renderTaskbar()
	end
end)

function onScroll(_axis, steps)
	if steps < 0 then
		noctalia.umbriel.action({ action = "window-focus-left" })
	elseif steps > 0 then
		noctalia.umbriel.action({ action = "window-focus-right" })
	end
end

renderTaskbar()
