--[[
	EGG HUNTER HUB - DISEÑO (UI) v5.5
	Va en la carpeta workspace del ejecutor como EggHunterHub_UI.lua; lo carga EggHunterHub.lua.
	Solo interfaz, sin lógica: panel compacto con estado, AUTO HOP, SALTAR, AUTO y ACTUALIZAR.
	Punto de enlace (arriba a la derecha): verde = el Worker responde, rojo = hay un problema, gris = sin datos aún.
	v5.5: se ve igual, trabaja menos. El panel se arma completo ANTES de ponerlo en pantalla y solo se toca lo que
	de verdad cambió (cada cambio, aunque sea al mismo valor de antes, cuesta).
]]

return function()
	local Players = game:GetService("Players")
	local UserInputService = game:GetService("UserInputService")
	local LocalPlayer = Players.LocalPlayer

	local WHITE = Color3.new(1, 1, 1)
	local HEAD_H, FULL_H = 46, 128

	local THEME = {
		Panel = Color3.fromRGB(20, 24, 40),
		Stroke = Color3.fromRGB(52, 60, 88),
		Muted = Color3.fromRGB(140, 152, 182),
		Accent = Color3.fromRGB(110, 120, 255),
		Green = Color3.fromRGB(70, 215, 150),
		Purple = Color3.fromRGB(160, 115, 250),
		Red = Color3.fromRGB(240, 85, 105),
		Cyan = Color3.fromRGB(70, 230, 230),
		Gold = Color3.fromRGB(255, 205, 60),
		Warn = Color3.fromRGB(255, 196, 90),
	}

	-- La lógica solo usa el nombre de la rareza
	local RARITIES = {}
	for _, n in ipairs({ "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Cosmic", "Secret", "Eternal", "Divine" }) do
		RARITIES[n] = { name = n }
	end
	local UNKNOWN_RARITY = { name = "Desconocida" }

	local UI = {
		THEME = THEME,
		RARITIES = RARITIES,
		UNKNOWN_RARITY = UNKNOWN_RARITY,
		minimized = false,
	}

	--==================================================
	-- HELPERS
	--==================================================
	local function new(class, props, parent)
		local obj = Instance.new(class)
		for k, v in pairs(props) do obj[k] = v end
		obj.Parent = parent
		return obj
	end

	-- Cambia una propiedad solo si es distinta de la que se puso la última vez
	local shown = {}
	local function put(obj, prop, value)
		local last = shown[obj]
		if not last then last = {} shown[obj] = last end
		if last[prop] == value then return end
		last[prop] = value
		obj[prop] = value
	end

	local function style(obj, radius, strokeColor, strokeTransparency)
		new("UICorner", { CornerRadius = UDim.new(0, radius) }, obj)
		if strokeTransparency then
			new("UIStroke", {
				Color = strokeColor,
				Thickness = 1,
				Transparency = strokeTransparency,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}, obj)
		end
		return obj
	end

	local LABEL_DEFAULTS = {
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = WHITE,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}
	local function label(parent, props)
		local p = table.clone(LABEL_DEFAULTS)
		for k, v in pairs(props) do p[k] = v end
		return new("TextLabel", p, parent)
	end

	local function flat(parent, text, color, size, pos, textSize)
		return style(new("TextButton", {
			Size = size,
			Position = pos,
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Text = text,
			TextColor3 = WHITE,
			Font = Enum.Font.GothamBold,
			TextSize = textSize or 11,
			AutoButtonColor = true,
		}, parent), 8)
	end

	--==================================================
	-- VENTANA
	--==================================================
	if _G.UIDExtractorGui then
		pcall(function() _G.UIDExtractorGui:Destroy() end)
	end

	local ScreenGui = new("ScreenGui", {
		Name = "UIDExtractorGui",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, nil)

	-- Prueba gethui() y, si falla, PlayerGui
	do
		local function try(getParent)
			pcall(function() ScreenGui.Parent = getParent() end)
			return ScreenGui.Parent ~= nil
		end
		-- PlayerGui solo se busca (y se espera) si gethui() no sirvió
		local placed = type(gethui) == "function" and try(gethui)
		if not placed then
			try(function()
				return LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 30)
			end)
		end
		if not ScreenGui.Parent then
			error("no se pudo colocar la interfaz (ni en gethui ni en PlayerGui)")
		end
	end
	_G.UIDExtractorGui = ScreenGui
	UI.Gui = ScreenGui

	local OFF_COLOR = THEME.Stroke

	local Main = style(new("Frame", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 60),
		Size = UDim2.fromOffset(320, FULL_H),
		BackgroundColor3 = THEME.Panel,
		BorderSizePixel = 0,
		Active = true,
		ClipsDescendants = true,
	}, nil), 12, THEME.Accent, 0.4)

	local Header = new("Frame", {
		Size = UDim2.new(1, 0, 0, HEAD_H),
		BackgroundTransparency = 1,
	}, Main)

	local Dot = style(new("Frame", {
		Size = UDim2.fromOffset(8, 8),
		Position = UDim2.fromOffset(14, 19),
		BackgroundColor3 = THEME.Muted,
		BorderSizePixel = 0,
	}, Header), 4)

	label(Header, {
		Text = "EGG HUNTER HUB",
		Size = UDim2.new(1, -110, 0, 16),
		Position = UDim2.fromOffset(30, 7),
		Font = Enum.Font.GothamBlack,
		TextSize = 13,
	})
	local Sub = label(Header, {
		Text = "Preparando...",
		Size = UDim2.new(1, -110, 0, 14),
		Position = UDim2.fromOffset(30, 25),
		TextSize = 10,
		Font = Enum.Font.Gotham,
		TextColor3 = THEME.Cyan,
	})

	-- Punto de enlace con el Worker (lo cambia UI.setLink)
	local LinkDot = style(new("Frame", {
		Name = "LinkDot",
		Size = UDim2.fromOffset(8, 8),
		Position = UDim2.new(1, -84, 0, 19),
		BackgroundColor3 = THEME.Muted,
		BorderSizePixel = 0,
	}, Header), 4)

	local MinBtn = flat(Header, "—", OFF_COLOR, UDim2.fromOffset(28, 28), UDim2.new(1, -66, 0, 9), 14)
	local CloseBtn = flat(Header, "×", THEME.Red, UDim2.fromOffset(28, 28), UDim2.new(1, -34, 0, 9), 16)

	local Body = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, HEAD_H + 4),
		Size = UDim2.new(1, -28, 1, -(HEAD_H + 12)),
	}, Main)

	local HopRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30) }, Body)
	local HopLabel = label(HopRow, {
		Text = "Salto automático apagado",
		Size = UDim2.new(1, -164, 1, 0),
		TextSize = 11,
		TextColor3 = THEME.Muted,
	})
	local AutoHopBtn = flat(HopRow, "AUTO HOP", OFF_COLOR, UDim2.fromOffset(82, 30), UDim2.new(1, -158, 0, 0), 10)
	local HopNowBtn = flat(HopRow, "SALTAR", THEME.Accent, UDim2.fromOffset(70, 30), UDim2.new(1, -70, 0, 0), 11)

	local InfoRow = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 38),
		Size = UDim2.new(1, 0, 0, 30),
	}, Body)
	local CountLabel = label(InfoRow, {
		Text = "",
		Size = UDim2.new(1, -164, 1, 0),
		TextSize = 11,
		TextColor3 = THEME.Muted,
	})
	local AutoBtn = flat(InfoRow, "AUTO", OFF_COLOR, UDim2.fromOffset(52, 30), UDim2.new(1, -158, 0, 0), 11)
	local RefreshBtn = flat(InfoRow, "ACTUALIZAR", THEME.Accent, UDim2.fromOffset(100, 30), UDim2.new(1, -100, 0, 0), 11)

	-- Tamaño: se ajusta a pantallas chicas
	local camera = workspace.CurrentCamera
	local lastW, lastH
	local function applySize()
		local vp = camera and camera.ViewportSize or Vector2.new(800, 600)
		local width = math.clamp(vp.X - 24, 280, 330)
		local height = UI.minimized and HEAD_H or FULL_H
		if width == lastW and height == lastH then return end
		lastW, lastH = width, height
		Main.Size = UDim2.fromOffset(width, height)
	end
	local viewConn = camera and camera:GetPropertyChangedSignal("ViewportSize"):Connect(applySize)
	applySize()

	-- Arrastre: solo escucha el movimiento mientras se arrastra de verdad
	do
		local dragging, dragStart, startPos, moveConn, endConn
		local function stopDrag()
			dragging = false
			if moveConn then moveConn:Disconnect() moveConn = nil end
			if endConn then endConn:Disconnect() endConn = nil end
		end

		Header.InputBegan:Connect(function(input)
			local t = input.UserInputType
			if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
			if dragging and t == Enum.UserInputType.Touch then return end -- un segundo dedo no cuenta
			stopDrag()
			dragging, dragStart, startPos = true, input.Position, Main.Position
			moveConn = UserInputService.InputChanged:Connect(function(i)
				local same
				if t == Enum.UserInputType.Touch then
					same = i == input -- solo el dedo que empezó a arrastrar
				else
					same = i.UserInputType == Enum.UserInputType.MouseMovement
				end
				if dragging and same then
					local delta = i.Position - dragStart
					Main.Position = UDim2.new(
						startPos.X.Scale, startPos.X.Offset + delta.X,
						startPos.Y.Scale, startPos.Y.Offset + delta.Y
					)
				end
			end)
			endConn = input.Changed:Connect(function()
				local s = input.UserInputState
				if s == Enum.UserInputState.End or s == Enum.UserInputState.Cancel then stopDrag() end
			end)
		end)
		ScreenGui.Destroying:Connect(stopDrag)
	end

	--==================================================
	-- API PÚBLICA
	--==================================================
	function UI.alive() return ScreenGui.Parent ~= nil end
	function UI.setSubtitle(text) put(Sub, "Text", text) end
	function UI.setHop(text, color)
		put(HopLabel, "Text", text)
		put(HopLabel, "TextColor3", color or THEME.Muted)
	end
	function UI.setRefreshing(on) put(RefreshBtn, "Text", on and "CARGANDO..." or "ACTUALIZAR") end
	function UI.setStats(available, best)
		put(CountLabel, "Text", tostring(available) .. " disp. • " .. tostring(best))
	end
	function UI.setAuto(on)
		put(AutoBtn, "BackgroundColor3", on and THEME.Green or OFF_COLOR)
		put(Dot, "BackgroundColor3", on and THEME.Green or THEME.Muted)
	end
	function UI.setLink(ok, text)
		put(LinkDot, "BackgroundColor3", ok and THEME.Green or THEME.Red)
		LinkDot:SetAttribute("status", tostring(text or ""))
	end
	function UI.setAutoHop(on)
		put(AutoHopBtn, "BackgroundColor3", on and THEME.Purple or OFF_COLOR)
	end

	--==================================================
	-- EVENTOS
	--==================================================
	MinBtn.MouseButton1Click:Connect(function()
		UI.minimized = not UI.minimized
		Body.Visible = not UI.minimized
		MinBtn.Text = UI.minimized and "+" or "—"
		applySize()
		if UI.onMinimize then UI.onMinimize(UI.minimized) end
	end)
	CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)
	RefreshBtn.MouseButton1Click:Connect(function() if UI.onRefresh then UI.onRefresh() end end)
	AutoBtn.MouseButton1Click:Connect(function() if UI.onAuto then UI.onAuto() end end)
	AutoHopBtn.MouseButton1Click:Connect(function() if UI.onAutoHop then UI.onAutoHop() end end)
	HopNowBtn.MouseButton1Click:Connect(function() if UI.onHopNow then UI.onHopNow() end end)

	ScreenGui.Destroying:Connect(function()
		if viewConn then viewConn:Disconnect() end
	end)

	Main.Parent = ScreenGui -- ya completo: se acomoda y se dibuja una sola vez

	return UI
end
