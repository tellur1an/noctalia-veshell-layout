-- Zero-gap 48x48 Veshell-style workspace rail for Umbriel.
-- Subscribes natively to Umbriel's compositor event stream (no polling) and
-- dispatches workspace switches via noctalia.umbriel.action.

local workspaces = {}
local hoveredKey: string? = nil

local function workspaceKey(ws): string
	if ws.id ~= nil and ws.id ~= "" then
		return tostring(ws.id)
	end
	if ws.name ~= nil and ws.name ~= "" then
		return tostring(ws.name)
	end
	return tostring(ws.index or "")
end

local function switchToWorkspace(ws)
	if ws.name ~= nil and ws.name ~= "" then
		noctalia.umbriel.action({
			action = "workspace-switch",
			workspace = ws.name,
		})
	elseif ws.index ~= nil then
		local req: { [string]: any } = {
			action = "workspace-switch",
			workspace = ws.index,
		}
		if ws.output ~= nil and ws.output ~= "" then
			req.output = ws.output
		end
		noctalia.umbriel.action(req)
	end
end

local function filteredWorkspaces()
	local myOutput = barWidget.outputName()
	local list = {}
	for _, ws in ipairs(workspaces) do
		if type(ws) == "table" and ws.output ~= nil then
			if myOutput == nil or myOutput == "" or ws.output == myOutput then
				table.insert(list, ws)
			end
		end
	end
	table.sort(list, function(a, b)
		return (a.index or 0) < (b.index or 0)
	end)
	return list
end

local function renderRail()
	local tiles = {}
	for _, ws in ipairs(filteredWorkspaces()) do
		local key = workspaceKey(ws)
		local label = (ws.name ~= nil and ws.name ~= "") and tostring(ws.name) or tostring(ws.index or "")
		local isActive = ws.active == true
		local isUrgent = ws.urgent == true
		local isOccupied = ws.occupied == true
		local isHovered = hoveredKey == key

		local tileFill = "surface/0"
		local accentFill = "surface/0"
		local iconColor = "on_surface/0.45"

		if isActive then
			tileFill = "surface_container_high"
			accentFill = "primary"
			iconColor = "on_surface"
		elseif isUrgent then
			tileFill = "error/0.2"
			accentFill = "error"
			iconColor = "error"
		elseif isHovered then
			tileFill = "on_surface/0.1"
			iconColor = "on_surface"
		elseif isOccupied then
			iconColor = "on_surface/0.85"
		end

		local wsRef = ws
		table.insert(
			tiles,
			ui.row({
				key = key,
				width = 48,
				height = 48,
				gap = 0,
				align = "center",
				fill = tileFill,
				radius = 0,
				onClick = function()
					switchToWorkspace(wsRef)
				end,
				onHover = function(state)
					if state == "true" then
						hoveredKey = key
					elseif hoveredKey == key then
						hoveredKey = nil
					end
					renderRail()
				end,
			}, {
				ui.box({
					width = 3,
					height = 48,
					fill = "surface/0",
					radius = 0,
				}),
				ui.row({
					width = 42,
					height = 48,
					align = "center",
					justify = "center",
				}, {
					ui.label({
						text = label,
						fontSize = 19,
						fontFamily = "FiraCode Nerd Font Propo",
						color = iconColor,
					}),
				}),
				ui.box({
					width = 3,
					height = 48,
					fill = accentFill,
					radius = 0,
				}),
			})
		)
	end

	barWidget.render(ui.column({
		gap = 0,
		width = 48,
	}, tiles))
end

noctalia.compositor.subscribe({ events = { "workspaces" } }, function(event, data)
	if event == "workspaces" and type(data) == "table" then
		workspaces = data
		renderRail()
	elseif event == "reset" then
		workspaces = {}
		hoveredKey = nil
		renderRail()
	end
end)

function onScroll(_axis, steps)
	if steps < 0 then
		noctalia.umbriel.action({ action = "workspace-previous" })
	elseif steps > 0 then
		noctalia.umbriel.action({ action = "workspace-next" })
	end
end

renderRail()
