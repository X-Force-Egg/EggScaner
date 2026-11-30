--[[
    EGG HUNTER HUB v4.1 - LÓGICA (usa EggHunterHub_UI.lua para el diseño, SIN cambios)

    INSTALACIÓN:
      1) EggHunterHub_UI.lua -> carpeta workspace del ejecutor (el diseño)
      2) EggHunterHub.lua    -> carpeta autoexec (este archivo)
      3) Sube este mismo archivo a tu GitHub (C.SCRIPT_URL) para que los saltos usen la versión nueva.
         Si tu ejecutor lo permite, también copia una vez este archivo a workspace como
         "EggHunterHub.lua": sirve de respaldo si GitHub falla justo al saltar.

    NOVEDADES v4.1 (multi-bot + descanso ligero) - requiere Worker v9.7 o más nuevo:
      - La lista de servidores la pide el WORKER una sola vez y la reparte a todos los bots
        (C.WORKER_SERVERS). Así los bots dejan de pelear por el límite (429) de Roblox al saltar.
        Si el Worker no puede, el bot pregunta a Roblox directo (C.WORKER_FALLBACK).
      - Latido: cada bot avisa "sigo vivo" al Worker (C.HEARTBEAT). El panel de administrador muestra
        cuántos hay activos / descansando / atascados / caídos y te llega un aviso push si uno se cae.
      - Descanso ligero: mientras descansa escanea más lento (C.REST_SCAN_SECONDS), la UI se actualiza
        cada pocos segundos, el latido se espacia y pide la lista de servidores justo antes de despertar.

    NOVEDADES v4.0 (estabilidad + autoexec + rendimiento):
      AUTOEXEC / NO SE TRABA
        - Espera a que el juego cargue antes de arrancar (autoexec temprano).
        - Se encola para el siguiente teletransporte AL ARRANCAR (antes solo al saltar), así
          también revive tras kicks, reinicios de servidor y reconexiones.
        - Evita arrancar dos veces (autoexec + queue_on_teleport a la vez).
        - Reintenta la descarga de UI / precios y repara archivos en caché dañados.
        - Todas las peticiones HTTP tienen tiempo límite (antes una petición colgada congelaba el salto).
        - Los bucles principales están protegidos con pcall: un error ya no mata el hilo.
        - Vigilante de salto atascado y de "servidor sin respuesta" (salta solo tras 75s sin escaneo).
        - Se acabó el cuelgue por InvokeServer que fallaba al instante.
        - Auto-reconexión si te desconectan o te sacan del servidor (cartel de error != teleport).
        - Si no hay soporte de archivos no se queda "calibrando" para siempre.
        - Opcional: C.PLACE_ID / aprende solo el PlaceId, para no correr en otros juegos.
      RENDIMIENTO
        - Modo bajo consumo: apaga el render 3D y baja los FPS (C.LOW_POWER_MODE). La UI sigue visible.
        - Guardado de estado con "debounce" (menos escrituras a disco) y vaciado antes de teletransportar.
        - La UI solo se actualiza cuando el texto cambia de verdad.
        - Firma de lista más barata, precios.lua se refresca solo en segundo plano (cada 6 h).
      SEGURIDAD
        - La clave del radar puede ir en el archivo EggHunterHub_key.txt (workspace) en vez de en el código.
]]

-- Espera a que el juego cargue (importante cuando corre desde autoexec)
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local okCoreGui, CoreGui = pcall(game.GetService, game, "CoreGui")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	task.wait(0.2)
	LocalPlayer = Players.LocalPlayer
end

-- Evita doble arranque (autoexec + queue_on_teleport casi a la vez)
do
	local prev = _G.EggHunterBootAt
	if type(prev) == "number" and os.clock() - prev >= 0 and os.clock() - prev < 8 then
		print("[EggHunter] Ya se está iniciando otra copia, esta se cancela.")
		return
	end
	_G.EggHunterBootAt = os.clock()
end

-- Identidad estable del bot (antes era el JobId, que cambia en cada salto)
local BOT_ID = tostring(LocalPlayer.UserId)
local canFile = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local ARRIVED_AT = os.clock() -- momento en que este script arrancó en este servidor

local httpRequest = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
local queueOnTeleport = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)

-- Semilla única por instancia para que varios bots no elijan el mismo servidor
pcall(function()
	local seed = math.floor(tick() * 100000) % 2147483647
	if game.JobId and #game.JobId >= 1 then
		seed = seed + game.JobId:byte(1) * 7919
	end
	seed = seed + (LocalPlayer.UserId % 100003)
	math.randomseed(seed)
end)

--==================================================
-- CONFIG
--==================================================
local C = {}
C.BASE_URL = "https://raw.githubusercontent.com/X-Force-Egg/EggScaner/main/"
C.UI_FILE = "EggHunterHub_UI.lua"
C.AUTO_REFRESH_SECONDS = 4
C.FAST_RETRY_SECONDS = 1.5

-- Arranque / robustez (v4.0)
C.PLACE_ID = 0                 -- 0 = aprende solo el PlaceId del juego de huevos; o pon el número exacto
C.QUEUE_ON_BOOT = true         -- se encola para el siguiente teleport apenas arranca
C.AUTO_REJOIN = true           -- si te desconectan, vuelve a entrar solo (solo con salto automático activo)
C.HTTP_TIMEOUT = 12            -- tiempo límite de cualquier petición HTTP
C.HOP_STUCK_SECONDS = 45       -- si buscar servidor tarda más que esto, se reinicia el salto
C.STUCK_HOP_SECONDS = 75       -- sin ningún escaneo bueno en este tiempo = salta de servidor
C.SAVE_DEBOUNCE = 0.7          -- agrupa escrituras del archivo de estado
C.PRICE_REFRESH_SECONDS = 6 * 3600
C.KEY_FILE = "EggHunterHub_key.txt"

-- Bajo consumo (recomendado para bots 24/7). La UI del hub sigue visible.
C.LOW_POWER_MODE = true        -- apaga el render 3D (pantalla del juego en negro); pon false si quieres verlo
C.FPS_CAP = 20                 -- límite de FPS en bajo consumo (si tu ejecutor tiene setfpscap)

-- Rendimiento de UI
C.MAX_CARDS = 10
C.ANIMATE_BORDER = false
C.BORDER_FPS = 12

-- Frescura / disponibilidad
C.AVAILABLE_STATES = { Slot = true, Dropped = true }
C.NOTIFY_UNKNOWN_STATE = true
C.DROP_UNKNOWN_STATE = false
C.STALE_CLEAR_SECONDS = 12
C.REVALIDATE_SETTLE = 1.2
C.REVALIDATE_TIMEOUT = 6
C.NOTIFY_MIN_REMAINING = 25
C.NOTIFY_RENEW_SETTLE = 6
C.DROPPED_PRIORITY_BOOST = 2
C.VALIDATION_DEBUG = false
C.NOTIFY_HOP_GRACE = 6

-- Espera a que el servidor se llene tras una renovación
C.EXPECTED_EGGS = 70
C.FILL_RATIO = 0.85
C.FILL_WAIT_MAX = 30   -- debe ser bastante menor que SEARCH_WINDOW
C.FILL_STABLE_SECONDS = 8

-- Salto de servidor (Optimizado Multi-Bot)
C.SCRIPT_URL = "https://raw.githubusercontent.com/X-Force-Egg/EggScaner/main/EggHunterHub.lua"
C.HOP_DELAY_SECONDS = 3
C.HOP_JITTER = 2
C.SCAN_TIMEOUT = 25
C.RARE_MIN_VALUE = 0
C.HUNT_IDLE_SECONDS = 300
C.MIN_PLAYERS = 1
C.MAX_PLAYERS_PREF = 5
C.MAX_PLAYERS_HARD = 7
C.HOP_PAGES = 2
C.LIST_MAX_AGE = 25
C.CACHE_SECONDS = 60
C.PICK_FAILS_BEFORE_RANDOM = 5
C.MIN_FREE_SLOTS = 1
C.VISITED_TTL = 1800
C.HOP_RETRY_SECONDS = 6
C.MIN_TELEPORT_GAP = 4
C.TELEPORT_WAIT = 45
C.BAD_SERVER_TTL = 900
C.HOP_MODE = "list"
C.FAILS_BEFORE_RANDOM = 3
C.SAVE_FILE = "EggHunterHub_state.json"

-- Salto cuando NO hay raro (true = sigue buscando en otros servidores durante la ventana)
C.HOP_WHEN_DRY = true
C.DRY_HOP_DELAY = 2
C.DRY_SCANS_NEEDED = 2
C.DRY_MIN_EGGS = 10
C.DRY_LOAD_GRACE = 12
C.ARRIVAL_FAST_SCANS = 4
C.ARRIVAL_SCAN_DELAY = 2

-- Worker compartido (v4.1)
C.VERSION = "4.1"
C.WORKER_SERVERS = true        -- la lista de servidores la pide el Worker una sola vez para todos los bots
C.WORKER_FALLBACK = true       -- si el Worker no puede darla, preguntar a Roblox directamente
C.HEARTBEAT = true             -- avisar al Worker "sigo vivo" (panel de bots + alertas)
C.HEARTBEAT_SECONDS = 60       -- el Worker puede cambiarlo; esto es solo el valor inicial

-- Descanso ligero (v4.1): cuando ya no hay nada que buscar hasta la próxima renovación
C.REST_SCAN_SECONDS = 12       -- escaneo más lento mientras descansa
C.REST_WAKE_BEFORE = 20        -- vuelve al ritmo normal estos segundos antes de la renovación
C.REST_UI_STEP = 5             -- el contador del descanso se actualiza cada tantos segundos
C.REST_PREFETCH_BEFORE = 15    -- pide la lista de servidores estos segundos antes de despertar
C.HEARTBEAT_REST_SECONDS = 90  -- latido más espaciado mientras descansa

-- Claim Multi-Bot
C.CLAIM_ENABLED = true
C.CLAIM_TTL = 360
C.AUTO_DISMISS_ERRORS = true
C.PICK_ENABLED = true
C.PICK_BATCH = 25
C.HOLD_IF_ALONE = true

-- Ciclo
C.CYCLE_MODE = "auto"
C.CYCLE_SECONDS = 300
C.CYCLE_OFFSET = 0
C.SEARCH_WINDOW = 235
C.QUICK_WINDOW = 60
C.CALIBRATION_TIMEOUT = 1500
C.MIN_NEW_FOR_SAMPLE = 10
C.CYCLE_RESET = false
C.CYCLE_DEBUG = false

-- Radar (Worker)
C.RELAY_URL = "https://egg-radar.danielgamas83.workers.dev"
C.RELAY_KEY = "Adrian2230@"
C.NOTIFY_RARITIES = { Secret = true, Eternal = true, Divine = true }
C.MIN_NOTIFY_VALUE = 300e6

-- La clave puede vivir en un archivo local (así no queda escrita en el código de GitHub)
if canFile then
	pcall(function()
		if isfile(C.KEY_FILE) then
			local k = readfile(C.KEY_FILE):gsub("%s+", "")
			if #k > 0 then C.RELAY_KEY = k end
		end
	end)
end

C.RELAY_KEY_MISSING = C.RELAY_URL ~= "" and C.RELAY_KEY == ""
C.RELAY_CONFIGURED = C.RELAY_URL ~= "" and not C.RELAY_KEY_MISSING

C.DEFAULT_PRICE = 10
C.SCALE_THRESHOLD = 5
C.SCALE_BIG_CONSTANT = 19.637875755794113
C.SCALE_SMALL_EXPONENT = 1.85
C.SCALE_BIG_EXPONENT = 1.2
C.MUTATION_MULTIPLIERS = { Golden = 2, Silver = 1.5, Rainbow = 3 }

-- Ajustes automáticos para móvil
local IS_MOBILE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
if IS_MOBILE then
	C.AUTO_REFRESH_SECONDS = 5.5
	C.ARRIVAL_SCAN_DELAY = 2.5
	C.MAX_CARDS = 7
	C.HOP_DELAY_SECONDS = 3
	C.HOP_JITTER = 2.5
end

--==================================================
-- UTILIDADES DE RED Y ARRANQUE
--==================================================

-- Ejecuta fn con tiempo límite. Devuelve: terminó(bool), ok(bool), resultado.
-- Seguro aunque fn falle al instante (antes eso dejaba el hilo colgado para siempre).
-- Úsalo solo dentro de hilos creados con task.spawn / task.delay.
local function runWithTimeout(timeout, fn, onLate)
	local thread = coroutine.running()
	local done, timedOut, okRes, result = false, false, false, nil

	task.spawn(function()
		local o, r = pcall(fn)
		if timedOut then
			if onLate then pcall(onLate) end
			return
		end
		done, okRes, result = true, o, r
		if coroutine.status(thread) == "suspended" then task.spawn(thread) end
	end)

	if not done then
		local timer = task.delay(timeout, function()
			if done or timedOut then return end
			timedOut = true
			if coroutine.status(thread) == "suspended" then task.spawn(thread) end
		end)
		coroutine.yield()
		if done then pcall(task.cancel, timer) end
	end
	return done, okRes, result
end

-- Petición HTTP con tiempo límite. Devuelve la tabla de respuesta o nil.
local function safeRequest(opts, timeout)
	if type(httpRequest) ~= "function" then return nil end
	local done, ok, res = runWithTimeout(timeout or C.HTTP_TIMEOUT, function() return httpRequest(opts) end)
	if done and ok and type(res) == "table" then return res end
	return nil
end

-- Descarga de texto con reintentos
local function fetchText(url, tries)
	for i = 1, tries or 4 do
		local ok, res = pcall(function() return game:HttpGet(url) end)
		if ok and type(res) == "string" and #res > 20 then return res end
		task.wait(math.min(i, 3))
	end
	return nil
end

-- Carga un módulo (UI / precios): primero el caché local; si está dañado lo vuelve a bajar
local function loadModule(file, expectType)
	local function tryRun(src)
		if type(loadstring) ~= "function" then return nil end
		local fn = loadstring(src)
		if not fn then return nil end
		local ok, res = pcall(fn)
		if ok and type(res) == expectType then return res end
		return nil
	end

	if canFile and isfile(file) then
		local ok, src = pcall(readfile, file)
		if ok and type(src) == "string" then
			local res = tryRun(src)
			if res then return res end
		end
	end

	for attempt = 1, 4 do
		local src = fetchText(C.BASE_URL .. file, 1)
		if src then
			local res = tryRun(src)
			if res then
				if canFile then pcall(writefile, file, src) end
				return res
			end
		end
		task.wait(1.5 * attempt)
	end
	return nil
end

-- Cola el script para el próximo teletransporte (kick, reinicio, salto...). Idempotente.
local QUEUE_CODE = string.format([[
local url = %q
local src
for i = 1, 6 do
	local ok, res = pcall(function() return game:HttpGet(url) end)
	if ok and type(res) == "string" and #res > 200 then
		src = res
		if type(writefile) == "function" then pcall(writefile, "EggHunterHub.lua", res) end
		break
	end
	task.wait(i)
end
if not src and type(isfile) == "function" and type(readfile) == "function" and isfile("EggHunterHub.lua") then
	local ok, res = pcall(readfile, "EggHunterHub.lua")
	if ok then src = res end
end
if src then
	local fn = loadstring(src)
	if fn then fn() end
end
]], C.SCRIPT_URL)

local queued = false
local function ensureQueued()
	if queued or not C.QUEUE_ON_BOOT or C.SCRIPT_URL == "" or type(queueOnTeleport) ~= "function" then return end
	if pcall(queueOnTeleport, QUEUE_CODE) then queued = true end
end
ensureQueued()

-- No correr en otros juegos (si el autoexec está activo en todos): usa PLACE_ID o el PlaceId aprendido
do
	local savedPlace
	if canFile then
		pcall(function()
			if isfile(C.SAVE_FILE) then
				local d = HttpService:JSONDecode(readfile(C.SAVE_FILE))
				if type(d) == "table" and type(d.placeId) == "number" then savedPlace = d.placeId end
			end
		end)
	end
	local want = (C.PLACE_ID ~= 0) and C.PLACE_ID or savedPlace
	if want and want ~= game.PlaceId then
		print("[EggHunter] Este lugar (" .. tostring(game.PlaceId) .. ") no es el del juego de huevos (" .. tostring(want) .. "): no arranco.")
		return
	end
end

--==================================================
-- CARGA DEL DISEÑO
--==================================================
local SORTS = {
	{ title = "Valor", field = "moneyRaw" },
	{ title = "Prioridad", field = "priority" },
	{ title = "Tamaño", field = "scale" },
}

local buildUI = loadModule(C.UI_FILE, "function")
if not buildUI then
	warn("[EggHunter] No se pudo cargar " .. C.UI_FILE .. " (revisa tu internet o guárdalo en la carpeta workspace).")
	return
end

local sortTitles = {}
for i, s in ipairs(SORTS) do sortTitles[i] = s.title end

local UI = buildUI({
	maxCards = C.MAX_CARDS,
	animateBorder = C.ANIMATE_BORDER,
	borderFps = C.BORDER_FPS,
	sortTitles = sortTitles,
})
local THEME, RARITIES, UNKNOWN_RARITY = UI.THEME, UI.RARITIES, UI.UNKNOWN_RARITY

-- Solo toca la UI cuando el texto cambia de verdad (menos trabajo por segundo)
local lastHopText, lastHopColor
local function setHop(text, color)
	if text == lastHopText and color == lastHopColor then return end
	lastHopText, lastHopColor = text, color
	UI.setHop(text, color)
end

if C.RELAY_KEY_MISSING then
	warn("[EggHunter] Falta RELAY_KEY: los avisos al radar están desactivados.")
end

--==================================================
-- PRECIOS
--==================================================
local PRICE_LIST = loadModule("precios.lua", "table")
if not PRICE_LIST then
	warn("[EggHunter] No se pudo cargar precios.lua: se usará el precio por defecto.")
	PRICE_LIST = {}
end

local PRICE_TABLE, RARITY_TABLE = {}, {}
for _, entry in ipairs(PRICE_LIST) do
	PRICE_TABLE[entry[2]] = entry[1]
	RARITY_TABLE[entry[2]] = entry[3]
end

--==================================================
-- LÓGICA DE HUEVOS
--==================================================
local function formatMoney(num)
	if num >= 1e12 then return string.format("%.2fT", num / 1e12) end
	if num >= 1e9 then return string.format("%.2fB", num / 1e9) end
	if num >= 1e6 then return string.format("%.2fM", num / 1e6) end
	if num >= 1e3 then return string.format("%.2fK", num / 1e3) end
	return string.format("%.2f", num)
end

local function serverClock()
	local okT, now = pcall(workspace.GetServerTimeNow, workspace)
	return okT and now or os.time()
end

local function getMutations(egg)
	local muts, seen = {}, {}
	if type(egg.Mutations) == "table" then
		for _, m in ipairs(egg.Mutations) do
			table.insert(muts, tostring(m))
			seen[tostring(m)] = true
		end
	end
	local base = egg.BaseMutation
	if base and base ~= "" and base ~= "None" and not seen[tostring(base)] then
		table.insert(muts, 1, tostring(base))
	end
	return muts
end

local function calculateValue(name, scale, muts)
	if scale ~= scale or scale < 0 then scale = 0 end
	local scaleFactor
	if scale > C.SCALE_THRESHOLD then
		scaleFactor = (scale / C.SCALE_THRESHOLD) ^ C.SCALE_BIG_EXPONENT * C.SCALE_BIG_CONSTANT
	else
		scaleFactor = scale ^ C.SCALE_SMALL_EXPONENT
	end

	local mutMult, unknown = 1, {}
	for _, m in ipairs(muts) do
		local mult = C.MUTATION_MULTIPLIERS[m]
		if mult then
			mutMult *= mult
		else
			table.insert(unknown, m)
		end
	end
	local money = (PRICE_TABLE[name] or C.DEFAULT_PRICE) * scaleFactor * mutMult
	if money ~= money or money == math.huge then money = 0 end
	return money, unknown
end

local function dropAge(droppedAt, now)
	if type(droppedAt) ~= "number" then return nil end
	local age = now - droppedAt
	if age < -15 or age > 7 * 86400 then return nil end
	return math.max(age, 0)
end

local warnedStates = {}
local function evaluateAvailability(stateName, carrier)
	if carrier ~= nil then return "unavailable", "lo lleva alguien" end
	if stateName == "Carried" then return "unavailable", "cargado" end
	if stateName ~= nil and C.AVAILABLE_STATES[stateName] then return "available", nil end
	if stateName == nil then return "unknown", "sin dato de estado" end
	if not warnedStates[stateName] then
		warnedStates[stateName] = true
		warn("[EggHunter] State desconocido en el snapshot:", stateName)
	end
	return "unknown", "estado desconocido: " .. stateName
end

local function buildEgg(egg, now)
	local muts = getMutations(egg)
	local name = egg.AssetCategory or egg.Name or egg.name or egg.Type or "Desconocido"
	local scale = tonumber(egg.AssetScale or egg.Scale or egg.Size) or 0
	local money, unknownMuts = calculateValue(name, scale, muts)

	local stateName = type(egg.State) == "string" and egg.State or nil
	local dropped = stateName == "Dropped"
	local status, reason = evaluateAvailability(stateName, egg.CarrierUserId)
	local area = egg.AreaId or egg.Area or egg.Zone

	local uid = egg.Uid or egg.UID or egg.uid or egg.Id or egg.id
		or string.format("%s|%.4f|%s|%s", name, scale, tostring(area), table.concat(muts, ","))

	return {
		uid = uid,
		key = tostring(uid) .. "|" .. name,
		name = name,
		area = area or "Zona",
		scale = scale,
		mutList = muts,
		unknownMuts = unknownMuts,
		money = formatMoney(money),
		moneyRaw = money,
		priority = money * (dropped and C.DROPPED_PRIORITY_BOOST or 1),
		rarity = RARITIES[RARITY_TABLE[name]] or UNKNOWN_RARITY,
		knownPrice = PRICE_TABLE[name] ~= nil,
		state = stateName,
		version = tonumber(egg.Version) or 0,
		age = dropped and dropAge(egg.DroppedAt, now) or nil,
		status = status,
		reason = reason,
	}
end

local function eggKey(e) return e.key end
local function notifyKey(e) return game.JobId .. "|" .. eggKey(e) end

local function isNotifiable(e)
	return e.status == "available" or (e.status == "unknown" and C.NOTIFY_UNKNOWN_STATE)
end

local function byField(field)
	return function(a, b)
		local ua, ub = a.status == "unavailable", b.status == "unavailable"
		if ua ~= ub then return not ua end
		if a[field] == b[field] then return tostring(a.uid) < tostring(b.uid) end
		return a[field] > b[field]
	end
end
for _, s in ipairs(SORTS) do s.compare = byField(s.field) end

--==================================================
-- ESTADO
--========================
