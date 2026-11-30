--[[
    EGG HUNTER HUB - DISEÑO (UI) v2 · versión ligera
    Guarda este archivo en la carpeta workspace de tu ejecutor como: EggHunterHub_UI.lua
    (y súbelo a tu GitHub junto a EggHunterHub.lua). Solo interfaz, nada de lógica de huevos.

    Qué cambió (la API que usa EggHunterHub.lua es la MISMA, no hay que tocar el otro archivo):
      - Sin degradados, sin animaciones, sin borde animado, sin efectos al pasar el mouse.
      - Cada tarjeta pasó de ~45 objetos a 7 (las etiquetas de zona/tamaño/mutaciones son una sola línea de texto).
      - La ventana es más compacta; las tarjetas se crean una vez y solo se actualizan si sus datos cambiaron.
      - Cambiar el tamaño de pantalla ya no lanza animaciones.
]]

return function(opts)
	local Players = game:GetService("Players")
	local UserInputService = game:GetService("UserInputService")
	local LocalPlayer = Players.LocalPlayer

	local WHITE = Color3.new(1, 1, 1)
	local HEADER_H, CARD_H = 44, 62
	local MAX_CARDS = opts.maxCards or 10

	--==================================================
	-- TEMA (mismos nombres que antes: el otro archivo usa THEME.Cyan, Green, Warn, Gold, Muted)
	--==================================================
	local THEME = {
		Bg = Color3.fromRGB(16, 19, 32),
		Panel = Color3.fromRGB(20, 24, 40),
		Card = Color3.fromRGB(28, 33, 54),
		Stroke = Color3.fromRGB(52, 60, 88),
		Muted = Color3.fromRGB(140, 152, 182),
		Accent = Color3.fromRGB(100, 110, 240),
		Green = Color3.fromRGB(70, 215, 150),
		Purple = Color3.fromRGB(125, 85, 215),
		Red = Color3.fromRGB(240, 85, 105),
		Pink = Color3.fromRGB(255, 90, 175),
		Cyan = Color3.fromRGB(70, 230, 230),
		Gold = Color3.fromRGB(255, 205, 60),
		Silver = Color3.fromRGB(200, 210, 225),
		Bronze = Color3.fromRGB(215, 135, 85),
		Warn = Color3.fromRGB(255, 196, 90),
	}
	local ON_AUTO = Color3.fromRGB(40, 150, 105)
	local RARITIES = {
		Common    = { name = "Common",    color = Color3.fromRGB(200, 200, 200) },
		Uncommon  = { name = "Uncommon",  color = Color3.fromRGB(120, 230, 120) },
		Rare      = { name = "Rare",      color = Color3.fromRGB(90, 170, 255) },
		Epic      = { name = "Epic",      color = Color3.fromRGB(190, 120, 255) },
		Legendary = { name = "Legendary", color = Color3.fromRGB(255, 200, 60) },
		Mythic    = { name = "Mythic",    color = Color3.fromRGB(255, 100, 110) },
		Cosmic    = { name = "Cosmic",    color = Color3.fromRGB(90, 230, 240) },
		Secret    = { name = "Secret",    color = Color3.fromRGB(235, 235, 255) },
		Eternal   = { name = "Eternal",   color = Color3.fromRGB(255, 150, 70) },
		Divine    = { name = "Divine",    color = Color3.fromRGB(255, 120, 200) },
	}
	local UNKNOWN_RARITY = { name = "Desconocida", color = Color3.fromRGB(160, 160, 160) }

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

	local function round(obj, radius)
		new("UICorner", { CornerRadius = UDim.new(0, radius) }, obj)
		return obj
	end

	local function label(parent, props)
		local p = {
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextColor3 = WHITE,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}
		for k, v in pairs(props) do p[k] = v end
		return new("TextLabel", p, parent)
	end

	local function button(parent, text, color, props)
		props.Text = text
		props.BackgroundColor3 = color
		props.TextColor3 = WHITE
		props.Font = Enum.Font.GothamBold
		props.TextSize = props.TextSize or 11
		props.BorderSizePixel = 0
		return round(new("TextButton", props, parent), 8)
	end

	--==================================================
	-- VENTANA
	--==================================================
	if _G.UIDExtractorGui then
		pcall(function() _G.UIDExtractorGui:Destroy() end)
	end

	local guiParent = LocalPlayer:WaitForChild("PlayerGui")
	pcall(function()
		if gethui then guiParent = gethui() end
	end)

	local ScreenGui = new("ScreenGui", {
		Name = "UIDExtractorGui",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, guiParent)
	_G.UIDExtractorGui = ScreenGui
	UI.Gui = ScreenGui

	local conns = {}

	local Main = round(new("Frame", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(360, 460),
		BackgroundColor3 = THEME.Bg,
		BorderSizePixel = 0,
		Active = true,
		ClipsDescendants = true,
	}, ScreenGui), 14)
	new("UIStroke", { Color = THEME.Stroke, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Main)

	-- Cabecera (también sirve para arrastrar)
	local Header = new("Frame", {
		Size = UDim2.new(1, 0, 0, HEADER_H),
		BackgroundColor3 = THEME.Panel,
		BorderSizePixel = 0,
	}, Main)

	label(Header, {
		Text = "EGG HUNTER HUB",
		Size = UDim2.new(1, -90, 0, 20),
		Position = UDim2.fromOffset(12, 5),
		Font = Enum.Font.GothamBlack,
		TextSize = 13,
	})
	local Subtitle = label(Header, {
		Text = "Preparando...",
		Size = UDim2.new(1, -90, 0, 14),
		Position = UDim2.fromOffset(12, 25),
		TextSize = 10,
		Font = Enum.Font.Gotham,
		TextColor3 = THEME.Cyan,
	})

	local MinimizeBtn = button(Header, "—", THEME.Card, {
		Size = UDim2.fromOffset(28, 28),
		Position = UDim2.new(1, -68, 0, 8),
	})
	local CloseBtn = button(Header, "×", THEME.Red, {
		Size = UDim2.fromOffset(28, 28),
		Position = UDim2.new(1, -36, 0, 8),
		TextSize = 16,
	})

	-- Cuerpo
	local Body = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, HEADER_H + 6),
		Size = UDim2.new(1, -20, 1, -(HEADER_H + 14)),
	}, Main)

	local StatsLabel = label(Body, {
		Text = "0 disponibles • mejor —",
		Size = UDim2.new(1, 0, 0, 18),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = THEME.Cyan,
	})
	local CountLabel = label(Body, {
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.fromOffset(0, 18),
		TextSize = 10,
		Font = Enum.Font.Gotham,
		TextColor3 = THEME.Muted,
	})

	-- Selector de orden
	local sortTitles = opts.sortTitles
	local sortButtons = {}
	for i, title in ipairs(sortTitles) do
		local b = button(Body, title, THEME.Card, {
			Size = UDim2.new(1 / #sortTitles, -4, 0, 26),
			Position = UDim2.new((i - 1) / #sortTitles, 2, 0, 38),
			TextSize = 11,
		})
		b.MouseButton1Click:Connect(function()
			if UI.onSort then UI.onSort(i) end
		end)
		sortButtons[i] = b
	end

	-- Botones: AUTO · ACTUALIZAR · AUTO HOP · SALTAR (una sola fila)
	local function actionButton(index, text, color, textSize)
		return button(Body, text, color, {
			Size = UDim2.new(0.25, -4, 0, 28),
			Position = UDim2.new((index - 1) * 0.25, 2, 0, 70),
			TextSize = textSize or 10,
		})
	end
	local AutoBtn = actionButton(1, "AUTO", THEME.Card)
	local RefreshBtn = actionButton(2, "ACTUALIZAR", THEME.Accent, 9)
	local AutoHopBtn = actionButton(3, "AUTO HOP", THEME.Card)
	local HopNowBtn = actionButton(4, "SALTAR", THEME.Accent)

	local HopLabel = label(Body, {
		Text = "Salto automático apagado",
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.fromOffset(2, 102),
		TextSize = 10,
		TextColor3 = THEME.Muted,
	})

	local Scroll = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, -122),
		Position = UDim2.fromOffset(0, 122),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = THEME.Accent,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, Body)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, Scroll)
	new("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 4) }, Scroll)

	local EmptyLabel = label(Body, {
		Text = "No se encontraron huevos todavía.",
		Size = UDim2.new(1, 0, 0, 30),
		Position = UDim2.fromOffset(0, 150),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = THEME.Muted,
		Visible = false,
	})

	--==================================================
	-- TAMAÑO Y ARRASTRE
	--==================================================
	local camera = workspace.CurrentCamera

	local function applySize()
		local vp = camera and camera.ViewportSize or Vector2.new(800, 600)
		local width = math.clamp(vp.X - 24, 280, 380)
		local height = UI.minimized and HEADER_H or math.clamp(vp.Y - 70, 280, 520)
		Main.Size = UDim2.fromOffset(width, height)
	end

	if camera then
		table.insert(conns, camera:GetPropertyChangedSignal("ViewportSize"):Connect(applySize))
	end
	applySize()

	do
		local dragging, dragStart, startPos

		Header.InputBegan:Connect(function(input)
			local t = input.UserInputType
			if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
				dragging, dragStart, startPos = true, input.Position, Main.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then dragging = false end
				end)
			end
		end)

		table.insert(conns, UserInputService.InputChanged:Connect(function(input)
			local t = input.UserInputType
			if dragging and (t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch) then
				local delta = input.Position - dragStart
				Main.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + delta.X,
					startPos.Y.Scale, startPos.Y.Offset + delta.Y
				)
			end
		end))
	end

	--==================================================
	-- TARJETAS REUTILIZABLES (7 objetos cada una)
	--==================================================
	local slots = {}

	local function createSlot(i)
		local slot = {}
		slot.card = round(new("Frame", {
			Size = UDim2.new(1, 0, 0, CARD_H),
			BackgroundColor3 = THEME.Card,
			BorderSizePixel = 0,
			LayoutOrder = i,
			Visible = false,
		}, Scroll), 10)

		slot.bar = new("Frame", {
			Size = UDim2.new(0, 3, 1, -16),
			Position = UDim2.fromOffset(0, 8),
			BackgroundColor3 = THEME.Muted,
			BorderSizePixel = 0,
		}, slot.card)

		slot.name = label(slot.card, {
			Size = UDim2.new(1, -110, 0, 18),
			Position = UDim2.fromOffset(12, 5),
			Font = Enum.Font.GothamBold,
			TextSize = 13,
		})
		slot.rarity = label(slot.card, {
			Size = UDim2.fromOffset(94, 18),
			Position = UDim2.new(1, -102, 0, 5),
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Right,
		})
		slot.info = label(slot.card, {
			Size = UDim2.new(1, -20, 0, 14),
			Position = UDim2.fromOffset(12, 24),
			Font = Enum.Font.Gotham,
			TextSize = 10,
			TextColor3 = THEME.Muted,
		})
		slot.value = label(slot.card, {
			Size = UDim2.new(0.6, 0, 0, 20),
			Position = UDim2.fromOffset(12, 40),
			Font = Enum.Font.GothamBlack,
			TextSize = 15,
			TextColor3 = THEME.Green,
		})
		slot.warn = label(slot.card, {
			Size = UDim2.new(0.4, -16, 0, 14),
			Position = UDim2.new(0.6, 0, 0, 43),
			Font = Enum.Font.Gotham,
			TextSize = 9,
			TextColor3 = THEME.Warn,
			TextXAlignment = Enum.TextXAlignment.Right,
			Visible = false,
		})
		return slot
	end

	local function slotSignature(i, e)
		return string.format("%d|%s|%s|%s|%s|%s|%.0f|%.3f", i, tostring(e.uid), e.name, tostring(e.version),
			e.status, e.age and math.floor(e.age / 10) or "-", e.moneyRaw, e.scale)
	end

	local function updateSlot(slot, i, e)
		slot.card.Visible = true
		local sig = slotSignature(i, e)
		if slot.sig == sig then return end
		slot.sig = sig

		local rc = e.rarity.color
		local un = e.status == "unavailable"
		local transp = un and 0.5 or 0

		slot.bar.BackgroundColor3 = un and THEME.Muted or rc
		slot.name.Text = "#" .. i .. "  " .. e.name
		slot.name.TextTransparency = transp
		slot.rarity.Text = string.upper(e.rarity.name)
		slot.rarity.TextColor3 = rc
		slot.rarity.TextTransparency = transp

		-- Una sola línea: estado • zona • tamaño • mutaciones
		local parts = {}
		if un then
			parts[1] = string.upper(e.reason or "NO DISPONIBLE")
		elseif e.state == "Dropped" then
			parts[1] = e.age and string.format("SUELTO %ds", math.floor(e.age)) or "SUELTO"
		elseif e.status == "unknown" then
			parts[1] = "ESTADO ?"
		end
		parts[#parts + 1] = tostring(e.area)
		parts[#parts + 1] = string.format("x%.2f", e.scale)
		if #e.mutList > 0 then parts[#parts + 1] = table.concat(e.mutList, ", ") end
		slot.info.Text = table.concat(parts, " • ")
		slot.info.TextColor3 = un and THEME.Red or THEME.Muted

		slot.value.Text = "$" .. e.money .. "/s"
		slot.value.TextTransparency = transp

		local warnings = {}
		if not e.knownPrice then warnings[#warnings + 1] = "precio base" end
		if #e.unknownMuts > 0 then warnings[#warnings + 1] = "mutación desconocida" end
		if #warnings > 0 then
			slot.warn.Text = "⚠ " .. table.concat(warnings, " • ")
			slot.warn.Visible = true
		else
			slot.warn.Visible = false
		end
	end

	--==================================================
	-- API PÚBLICA (igual que antes)
	--==================================================
	function UI.alive() return ScreenGui.Parent ~= nil end
	function UI.setSubtitle(text) Subtitle.Text = text end
	function UI.setHop(text, color)
		HopLabel.Text = text
		HopLabel.TextColor3 = color or THEME.Muted
	end
	function UI.setRefreshing(on) RefreshBtn.Text = on and "CARGANDO..." or "ACTUALIZAR" end

	function UI.setStats(available, best, countText, isEmpty)
		StatsLabel.Text = available .. " disponibles • mejor " .. best
		CountLabel.Text = countText
		EmptyLabel.Visible = isEmpty
	end

	local lastSort
	function UI.setSort(index)
		if lastSort == index then return end
		lastSort = index
		for i, b in ipairs(sortButtons) do
			b.BackgroundColor3 = i == index and THEME.Accent or THEME.Card
			b.TextColor3 = i == index and WHITE or THEME.Muted
		end
	end

	function UI.setAuto(on) AutoBtn.BackgroundColor3 = on and ON_AUTO or THEME.Card end
	function UI.setAutoHop(on) AutoHopBtn.BackgroundColor3 = on and THEME.Purple or THEME.Card end

	-- `top` ya viene ordenado y recortado a MAX_CARDS
	function UI.renderCards(top)
		for i = 1, MAX_CARDS do
			local e = top[i]
			if e then
				slots[i] = slots[i] or createSlot(i)
				updateSlot(slots[i], i, e)
			elseif slots[i] then
				slots[i].card.Visible = false
				slots[i].sig = nil
			end
		end
	end

	function UI.invalidate()
		for _, s in pairs(slots) do s.sig = nil end
	end

	--==================================================
	-- EVENTOS
	--==================================================
	MinimizeBtn.MouseButton1Click:Connect(function()
		UI.minimized = not UI.minimized
		Body.Visible = not UI.minimized
		MinimizeBtn.Text = UI.minimized and "+" or "—"
		if not UI.minimized then UI.invalidate() end
		applySize()
		if UI.onMinimize then UI.onMinimize(UI.minimized) end
	end)
	CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)
	RefreshBtn.MouseButton1Click:Connect(function() if UI.onRefresh then UI.onRefresh() end end)
	AutoBtn.MouseButton1Click:Connect(function() if UI.onAuto then UI.onAuto() end end)
	AutoHopBtn.MouseButton1Click:Connect(function() if UI.onAutoHop then UI.onAutoHop() end end)
	HopNowBtn.MouseButton1Click:Connect(function() if UI.onHopNow then UI.onHopNow() end end)

	ScreenGui.Destroying:Connect(function()
		for _, c in ipairs(conns) do c:Disconnect() end
	end)

	return UI
end
