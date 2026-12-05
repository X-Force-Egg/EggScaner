--[[
    EGG HUNTER HUB v4.9 - LÓGICA (usa EggHunterHub_UI.lua para el diseño, SIN cambios)

    NOVEDADES v4.9 (avisos solo desde Cosmic):
      - Se detecta y se muestra todo igual que antes, pero NO se avisa (ni cuenta como "raro aquí") de huevos
        de las zonas viejas: Forest, Lake, Desert, Jungle, Snow, Volcano, Abyss y Prehistoric.
      - Todo lo demás avisa: Cosmic, Cherry Blossom, Tundra, Alien y cualquier zona nueva.
      - Se configura con C.NO_NOTIFY_AREAS (lista de zonas viejas que no avisan).
      - El bioma de tormenta (cualquier zona con "storm" en el nombre) tampoco avisa.
      - C.ALWAYS_NOTIFY_AREAS: excepciones que siempre avisan (Enchanted Forest, aunque contenga "forest").

    NOVEDADES v4.8 (cada bot elige su servidor SOLO):
      - Se apaga el broker: el Worker ya no reserva ni asigna servidores (nada de /api/claim ni /api/claim/pick).
        Cada bot elige por su cuenta, al azar, entre los mejores servidores de la lista (nunca vacíos).
      - Para volver al sistema de reservas del Worker basta poner C.CLAIM_ENABLED = true.
      - Sigue igual: lista compartida del Worker, latido, marcar servidores malos (ahora cada bot recuerda
        solo los suyos) y la reconexión del 279 de la v4.7.

    NOVEDADES v4.7 (error 279 "no hay respuesta del servidor" / servidores vacíos o muertos):
      - Nunca se manda a un servidor con 0 jugadores (suelen ser servidores que Roblox ya está cerrando y
        no contestan: ese era el origen del 279). Se prefieren los de 2+ jugadores.
      - Las listas de servidores se reusan menos tiempo (más frescas): una lista vieja trae servidores que ya murieron.
      - Un servidor que falla (279, teleport que no entra...) queda marcado como malo 15 min AUNQUE el script
        se reinicie en otro servidor (antes se olvidaba en cada salto) y ya NO se libera su reserva en el Worker,
        así los demás bots tampoco lo vuelven a elegir.
      - Con el error 279 ya NO se pulsa "Reintentar" (volvía al mismo servidor muerto). Ahora entra a un servidor
        NUEVO con gente, elegido por el mismo sistema de saltos; cada 3er intento deja que Roblox elija uno solo.
        El botón "Reintentar" queda solo como último recurso para otros errores.
      - Mientras reconecta, la cacería se pausa (antes podía mandar dos teleports a la vez).

    NOVEDADES v4.6 (arranque desde autoexec más difícil de romper):
      - Ya no se "baja de versión" sola: la copia de GitHub solo reemplaza a la local si su versión es igual
        o mayor (C.VERSION). Antes, si en GitHub había una versión más vieja, pisaba la local en el siguiente salto.
      - Si el arranque falla (red caída, diseño que no baja...), reintenta durante ~30 min en vez de rendirse a los 8 intentos.
      - C.VERSION ahora coincide con la versión real (el latido al Worker decía 4.4).

    NOVEDADES v4.5 (error 279 / "no hay respuesta del servidor"):
      - Tras una desconexión, el primer intento de volver a entrar sale a los 3 s (antes 7 s).
      - Además de TeleportService, pulsa solo el botón "Reintentar/Reconectar" del cartel de Roblox
        (mejor esfuerzo: depende de que el ejecutor tenga firesignal o getconnections).
      - Los intentos alternan entre botón y teleport para que uno no estorbe al otro.

    NOVEDADES v4.4 (todo se actualiza solo, y si una versión sale mala se vuelve a la última buena):
      - El archivo de autoexec ahora es un LANZADOR: si existe la copia local (workspace/EggHunterHub.lua,
        la que se actualiza sola desde GitHub) corre esa; solo usa su propio contenido si no hay copia local.
        Así el autoexec ya no se queda viejo tras un kick o reinicio.
      - El diseño (EggHunterHub_UI.lua) también se revisa en GitHub una vez por salto, en segundo plano:
        si hay uno nuevo que compile lo guarda para el siguiente salto, igual que el script.
      - Marcha atrás: cuando una versión arranca bien se guarda como "última buena"
        (EggHunterHub.good.lua / EggHunterHub_UI.good.lua). Si una versión nueva truena, vuelve a la última buena.
      - Primera vez con esta versión: copia este archivo a workspace como EggHunterHub.lua (o bórralo y deja
        que lo baje de GitHub) para que el lanzador no use una copia local vieja.

    NOVEDADES v4.3 (el bot ya no se queda muerto tras un rato de saltos):
      - Arranque tras cada salto a prueba de fallos: las descargas tienen tiempo límite, solo se usa/guarda
        un script que compile (una página de error ya no daña la copia de respaldo) y, si algo falla al
        arrancar, reintenta en vez de quedarse sin correr. Antes un solo fallo dejaba al bot muerto.
      - Archivo de estado propio por cuenta (EggHunterHub_state_<UserId>.json): varios clientes ya no se pisan
        el mismo archivo (un JSON dañado dejaba el salto automático apagado). Migra solo desde el archivo
        antiguo y, si un archivo se daña, rescata el salto automático.
      - Nunca se queda más de MAX_STAY_SECONDS (15 min) en el mismo servidor, ni calibrando más de
        CALIBRATION_MAX_STAY (7 min) seguidos: lo calibrado se guarda y sigue en otro servidor.
      - Cada salto arranca con la copia LOCAL (workspace/EggHunterHub.lua) y revisa GitHub en segundo plano:
        si hay una versión nueva y compila, la guarda para el siguiente salto y este sigue con la local.
        Solo descarga primero si todavía no existe copia local.
      - Un error de la interfaz ya no tumba la lógica (escaneo, avisos, saltos).
      - Menos trabajo por escaneo: el seguimiento de renovaciones solo corre mientras calibra.

    NOVEDADES v4.2 (menos desconexiones):
      - Reconexión más completa: además del cartel de error, detecta el error por GuiService y
        la caída de red (NetworkClient). Ya no depende solo de poder abrir CoreGui.
      - Registro de desconexiones en EggHunterHub_disconnects.log (código + motivo), para saber
        POR QUÉ te sacan y no adivinar.
      - Arranque desde autoexec más fiable: si una copia falla, la otra ya no se queda cancelada;
        reintenta la descarga del diseño en vez de rendirse; espera a PlayerGui; guarda una copia
        de respaldo en workspace (EggHunterHub.lua) la primera vez.
      - Registro de arranque en EggHunterHub_boot.log (workspace): ahí queda escrito cuándo arrancó,
        qué ejecutor/funciones tiene y, si el script se cae, el error exacto. No hace falta consola.
      - Modo lite de la interfaz (C.UI_LITE = true): panel compacto, sin tarjetas ni animaciones.
        Usa el EggHunterHub_UI.lua nuevo; con C.UI_LITE = false vuelve el diseño completo.
      - Saltos más calmados (MIN_TELEPORT_GAP 4->8, retrasos un poco mayores): saltar cada ~5 s
        provoca "Flooded" (772) y Roblox termina cortando la conexión.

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

-- LANZADOR (v4.4): el autoexec nunca se queda viejo. Si ya hay una copia local en workspace
-- (EggHunterHub.lua, la que se actualiza sola desde GitHub) se corre esa y esta copia se retira.
-- Si no hay copia local (primera vez) o está dañada, sigue con este mismo archivo.
-- Cuando el script lo arranca el código encolado (queue_on_teleport), este paso se salta (_G.EggHunterLocalRun).
if not _G.EggHunterLocalRun
	and type(isfile) == "function" and type(readfile) == "function" and type(loadstring) == "function" then
	local okL, fnL = pcall(function()
		if not isfile("EggHunterHub.lua") then return nil end
		local srcL = readfile("EggHunterHub.lua")
		if type(srcL) ~= "string" or #srcL < 5000 then return nil end
		return loadstring(srcL)
	end)
	if okL and type(fnL) == "function" then
		_G.EggHunterLocalRun = true
		local okR, errR = pcall(fnL)
		if okR then return end
		warn("[EggHunter] la copia local falló al arrancar, sigo con este archivo: " .. tostring(errR))
	end
end

-- Registro de arranque: consola (F9) + archivo workspace/EggHunterHub_boot.log
local function __log(msg)
	print("[EggHunter] " .. tostring(msg))
	if type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function" then
		pcall(function()
			local old = isfile("EggHunterHub_boot.log") and readfile("EggHunterHub_boot.log") or ""
			if #old > 12000 then old = old:sub(-6000) end
			writefile("EggHunterHub_boot.log", old .. os.date("%Y-%m-%d %H:%M:%S") .. " | " .. tostring(msg) .. "\n")
		end)
	end
end

do
	local okE, exName, exVer = pcall(function() return identifyexecutor() end)
	__log(string.format("v4.8 iniciando • ejecutor=%s • cargado=%s • placeId=%s • queue_on_teleport=%s • archivos=%s • http=%s",
		okE and (tostring(exName) .. " " .. tostring(exVer or "")) or "desconocido",
		tostring(game:IsLoaded()), tostring(game.PlaceId),
		tostring(type(queue_on_teleport) == "function" or type(queueonteleport) == "function"
			or (type(syn) == "table" and type(syn.queue_on_teleport) == "function")),
		tostring(type(writefile) == "function"),
		tostring(type(request) == "function" or type(http_request) == "function"
			or (type(syn) == "table" and type(syn.request) == "function")
			or (type(http) == "table" and type(http.request) == "function"))))
end

local function __main()

local H = {}   -- ayudas (una sola variable local para no pasar el límite de 200 del bloque)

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
		-- Otra copia (autoexec / queue_on_teleport) está arrancando: espero a ver si le sale bien.
		-- Antes esta copia se cancelaba sin más, y si la primera fallaba no arrancaba ninguna.
		__log("Hay otra copia arrancando, espero a ver si le sale bien...")
		task.wait(15)
		if _G.EggHunterInstance ~= nil then
			__log("La otra copia ya está corriendo, esta se cancela.")
			return
		end
		__log("La otra copia no llegó a arrancar, sigo yo.")
	end
	_G.EggHunterBootAt = os.clock()
end

-- Si el arranque falla, libera la guardia para que otra copia (o un reintento) pueda arrancar
local function abortBoot(reason)
	_G.EggHunterBootAt = nil
	__log("No arranca: " .. tostring(reason))
end

-- En autoexec temprano PlayerGui puede no existir todavía
pcall(function() LocalPlayer:WaitForChild("PlayerGui", 30) end)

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
C.REJOIN_ON_NETWORK_LOSS = true -- también reconecta si se cae la red/conexión (no solo con cartel)
C.DISCONNECT_LOG = "EggHunterHub_disconnects.log" -- "" = no guardar registro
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
C.UI_LITE = true                -- true = panel compacto y liviano (sin tarjetas); false = diseño completo con tarjetas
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
C.HOP_DELAY_SECONDS = 4
C.HOP_JITTER = 2
C.SCAN_TIMEOUT = 25
C.RARE_MIN_VALUE = 0
C.HUNT_IDLE_SECONDS = 300
C.MIN_PLAYERS = 1              -- (v4.7) mínimo real: nunca se salta a un servidor con menos jugadores que esto (0 = vacío/muriendo)
C.PREFER_MIN_PLAYERS = 2       -- (v4.7) primero se intentan servidores con al menos tantos jugadores
C.MAX_PLAYERS_PREF = 5
C.MAX_PLAYERS_HARD = 7
C.HOP_PAGES = 2
C.LIST_MAX_AGE = 20
C.CACHE_SECONDS = 30            -- (v4.7) antes 60: una lista vieja trae servidores ya muertos
C.PICK_FAILS_BEFORE_RANDOM = 5
C.MIN_FREE_SLOTS = 1
C.VISITED_TTL = 1800
C.HOP_RETRY_SECONDS = 6
C.MIN_TELEPORT_GAP = 8
C.TELEPORT_WAIT = 45
C.BAD_SERVER_TTL = 900
C.HOP_MODE = "list"
C.FAILS_BEFORE_RANDOM = 3
C.LEGACY_SAVE_FILE = "EggHunterHub_state.json"                 -- archivo antiguo (compartido): solo se lee para migrar
C.SAVE_FILE = "EggHunterHub_state_" .. BOT_ID .. ".json"       -- un archivo por cuenta
C.MAX_STAY_SECONDS = 900       -- red de seguridad: nunca más de esto en el mismo servidor
C.CALIBRATION_MAX_STAY = 420   -- calibrando: máximo en un servidor; luego sigue en otro (las muestras se guardan)

-- Salto cuando NO hay raro (true = sigue buscando en otros servidores durante la ventana)
C.HOP_WHEN_DRY = true
C.DRY_HOP_DELAY = 3.5
C.DRY_SCANS_NEEDED = 2
C.DRY_MIN_EGGS = 10
C.DRY_LOAD_GRACE = 12
C.ARRIVAL_FAST_SCANS = 4
C.ARRIVAL_SCAN_DELAY = 2

-- Worker compartido (v4.1)
C.VERSION = "4.8"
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
-- (v4.8) false = sin broker: el Worker NO reserva ni asigna servidores, cada bot elige solo.
-- Con false se bloquean entre sí las cuentas para que no coincidan; true = vuelve a las reservas del Worker.
C.CLAIM_ENABLED = false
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

-- (v4.9) Zonas VIEJAS que NO avisan. Todo lo demás avisa:
-- Cosmic, Cherry Blossom, Tundra, Alien y cualquier zona nueva que agreguen. Se reconocen por un trozo del
-- nombre, sin importar mayúsculas, espacios o guiones.
C.NO_NOTIFY_AREAS = { "forest", "lake", "desert", "jungle", "snow", "volcano", "abyss", "prehistoric", "storm" }
-- Excepciones: zonas que SIEMPRE avisan aunque su nombre contenga una palabra de la lista de arriba
-- (ej. "Enchanted Forest" contiene "forest", pero SÍ debe avisar).
C.ALWAYS_NOTIFY_AREAS = { "enchanted" }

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
	C.HOP_DELAY_SECONDS = 4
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

-- game:HttpGet no tiene tiempo límite: una conexión colgada dejaba el arranque congelado para siempre
function H.httpGet(url, timeout)
	local done, body = false, nil
	task.spawn(function()
		local ok, res = pcall(function() return game:HttpGet(url) end)
		if ok and type(res) == "string" then body = res end
		done = true
	end)
	local waited = 0
	while not done and waited < timeout do waited += task.wait(0.2) end
	return body
end

-- Número de versión que trae un script (C.VERSION = "4.6" -> 4006); 0 si no se puede leer
function H.verOf(src)
	if type(src) ~= "string" then return 0 end
	local _, b = string.find(src, 'C.VERSION = "', 1, true)
	if not b then return 0 end
	local e = string.find(src, '"', b + 1, true)
	if not e then return 0 end
	local v = string.sub(src, b + 1, e - 1)
	local dot = string.find(v, ".", 1, true)
	local maj = tonumber(dot and string.sub(v, 1, dot - 1) or v) or 0
	local min = tonumber(dot and string.sub(v, dot + 1) or "0") or 0
	return maj * 1000 + min
end

-- Descarga de texto con reintentos
local function fetchText(url, tries)
	for i = 1, tries or 4 do
		local res = H.httpGet(url, C.HTTP_TIMEOUT)
		if res and #res > 20 then return res end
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
-- Es lo que revive al bot en cada servidor nuevo, así que no puede rendirse: descarga con tiempo límite,
-- solo acepta un script que compile, cae al respaldo local y sigue reintentando varios minutos.
local QUEUE_CODE = string.format([[
local url = %q
local CACHE = "EggHunterHub.lua"
local files = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
if not game:IsLoaded() then game.Loaded:Wait() end

local function httpGet(u, timeout)
	local done, body = false, nil
	task.spawn(function()
		local ok, res = pcall(function() return game:HttpGet(u) end)
		if ok and type(res) == "string" then body = res end
		done = true
	end)
	local waited = 0
	while not done and waited < timeout do waited = waited + task.wait(0.2) end
	return body
end

local function compile(src)
	if type(src) ~= "string" or #src < 5000 or type(loadstring) ~= "function" then return nil end
	local ok, fn = pcall(loadstring, src)
	return ok and fn or nil
end

local GOOD = "EggHunterHub.good.lua" -- la última versión que llegó a arrancar bien

local function readFileFn(name)
	if not files then return nil end
	local okR, src = pcall(function() return isfile(name) and readfile(name) or nil end)
	if not okR then return nil end
	local fn = compile(src)
	if fn then return fn, src end
	return nil
end

-- Número de versión de un script (C.VERSION = "4.6" -> 4006); 0 si no se puede leer.
-- OJO: este texto pasa por string.format, así que aquí dentro no puede haber el símbolo de porcentaje.
local function verOf(src)
	if type(src) ~= "string" then return 0 end
	local _, b = string.find(src, 'C.VERSION = "', 1, true)
	if not b then return 0 end
	local e = string.find(src, '"', b + 1, true)
	if not e then return 0 end
	local v = string.sub(src, b + 1, e - 1)
	local dot = string.find(v, ".", 1, true)
	local maj = tonumber(dot and string.sub(v, 1, dot - 1) or v) or 0
	local min = tonumber(dot and string.sub(v, dot + 1) or "0") or 0
	return maj * 1000 + min
end

-- Revisa GitHub sin frenar el arranque: si hay una versión igual o más nueva que compile, la guarda para el próximo salto
-- (una versión más vieja en GitHub nunca pisa a la local)
local function checkUpdate(current)
	if _G.EggHunterUpdChecked then return end
	_G.EggHunterUpdChecked = true
	task.spawn(function()
		for i = 1, 3 do
			local src = httpGet(url, 12)
			if compile(src) then
				if files and src ~= current and verOf(src) >= verOf(current) then pcall(writefile, CACHE, src) end
				return
			end
			task.wait(i * 2)
		end
	end)
end

-- Ya viene del código encolado: el lanzador del autoexec no vuelve a buscar la copia local
_G.EggHunterLocalRun = true

for attempt = 1, 20 do
	if _G.EggHunterInstance ~= nil then break end
	local fn, src, usedGood
	-- si la copia local ya falló un par de veces, alterna con la última que funcionó
	if attempt >= 3 and math.fmod(attempt, 2) == 1 then
		fn, src = readFileFn(GOOD)
		usedGood = fn ~= nil
	end
	if not fn then
		fn, src = readFileFn(CACHE)
		if fn then
			checkUpdate(src)
		else
			-- todavía no hay copia local (o está dañada): se descarga una vez y se guarda
			local net = httpGet(url, 12)
			fn = compile(net)
			src = net
			if fn and files then pcall(writefile, CACHE, net) end
		end
	end
	if fn then
		local ok, err = pcall(fn)
		if not ok then warn("[EggHunter] el arranque falló: " .. tostring(err)) end
		task.wait(20)
		if _G.EggHunterInstance ~= nil then
			-- arrancó bien: esta versión pasa a ser la "última buena"
			if files and src and not usedGood then
				pcall(function()
					if not (isfile(GOOD) and readfile(GOOD) == src) then writefile(GOOD, src) end
				end)
			end
			break
		end
	end
	task.wait(math.min(attempt * 5, 30))
end
]], C.SCRIPT_URL)

local queued = false
local function ensureQueued()
	if queued or not C.QUEUE_ON_BOOT or C.SCRIPT_URL == "" or type(queueOnTeleport) ~= "function" then return end
	if pcall(queueOnTeleport, QUEUE_CODE) then queued = true end
end
ensureQueued()

-- Lee el estado: primero el archivo de esta cuenta y, si no existe, el antiguo (migración).
-- Si el JSON está dañado (dos clientes escribiendo a la vez, corte al teletransportar) rescata lo básico
-- en vez de arrancar con el salto automático apagado.
function H.readState()
	if not canFile then return nil end
	local salvaged
	for _, f in ipairs({ C.SAVE_FILE, C.LEGACY_SAVE_FILE }) do
		local okR, raw = pcall(function() return isfile(f) and readfile(f) or nil end)
		if okR and type(raw) == "string" and #raw > 2 then
			local okJ, d = pcall(function() return HttpService:JSONDecode(raw) end)
			if okJ and type(d) == "table" then return d end
			if not salvaged then
				salvaged = { autoHop = raw:find('"autoHop"%s*:%s*true') ~= nil }
				local pid = raw:match('"placeId"%s*:%s*(%d+)')
				if pid then salvaged.placeId = tonumber(pid) end
			end
		end
	end
	return salvaged
end

-- No correr en otros juegos (si el autoexec está activo en todos): usa PLACE_ID o el PlaceId aprendido
do
	local savedPlace
	if canFile then
		pcall(function()
			local d = H.readState()
			if type(d) == "table" and type(d.placeId) == "number" then savedPlace = d.placeId end
		end)
	end
	local want = (C.PLACE_ID ~= 0) and C.PLACE_ID or savedPlace
	if want and want ~= game.PlaceId then
		abortBoot("este lugar (" .. tostring(game.PlaceId) .. ") no es el del juego de huevos (" .. tostring(want) .. ")")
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

local buildUI
for round = 1, 6 do
	buildUI = loadModule(C.UI_FILE, "function")
	if buildUI then break end
	warn(string.format("[EggHunter] No se pudo cargar %s (intento %d/6), reintento en 5s...", C.UI_FILE, round))
	task.wait(5)
end
if not buildUI then
	warn("[EggHunter] No se pudo cargar " .. C.UI_FILE .. " (revisa tu internet o guárdalo en la carpeta workspace).")
	abortBoot("sin diseño (UI)")
	return "retry"
end

__log("diseño cargado, armando la interfaz")

-- Revisa si hay un diseño (UI) nuevo en GitHub, igual que con el script: una vez por salto, en segundo plano.
-- Solo se guarda si compila y devuelve la función del diseño; se usa desde el próximo salto.
H.UI_GOOD = "EggHunterHub_UI.good.lua" -- el último diseño que se armó bien
if canFile and not _G.EggHunterUiChecked then
	_G.EggHunterUiChecked = true
	task.spawn(function()
		pcall(function()
			task.wait(8)
			local src = fetchText(C.BASE_URL .. C.UI_FILE, 3)
			if type(src) ~= "string" or #src < 500 or type(loadstring) ~= "function" then return end
			local fn = loadstring(src)
			if not fn then return end
			local okM, res = pcall(fn)
			if not (okM and type(res) == "function") then return end
			local old = isfile(C.UI_FILE) and readfile(C.UI_FILE) or nil
			if src ~= old then writefile(C.UI_FILE, src) end
		end)
	end)
end

-- Revisa si hay una versión nueva en GitHub (una vez por salto, en segundo plano). Si la hay, la guarda en
-- workspace para el próximo salto; este sigue con lo que ya está corriendo.
if canFile and C.SCRIPT_URL ~= "" and not _G.EggHunterUpdChecked then
	_G.EggHunterUpdChecked = true
	task.spawn(function()
		pcall(function()
			task.wait(6)
			local src = fetchText(C.SCRIPT_URL, 3)
			if not (src and #src > 5000 and type(loadstring) == "function" and loadstring(src)) then return end
			local old = isfile("EggHunterHub.lua") and readfile("EggHunterHub.lua") or nil
			-- solo reemplaza si GitHub trae la misma versión o una más nueva (nunca baja de versión)
			if src ~= old and H.verOf(src) >= H.verOf(old) then writefile("EggHunterHub.lua", src) end
		end)
	end)
end

local sortTitles = {}
for i, s in ipairs(SORTS) do sortTitles[i] = s.title end

-- La interfaz va envuelta: si un método de la UI falla, la lógica (escaneo, avisos, saltos) sigue en vez de caerse con ella.
do
	local uiOpts = {
		maxCards = C.MAX_CARDS,
		lite = C.UI_LITE,
		animateBorder = C.ANIMATE_BORDER,
		borderFps = C.BORDER_FPS,
		sortTitles = sortTitles,
	}
	local okUI, uiRes = pcall(buildUI, uiOpts)
	if not okUI and canFile then
		-- El diseño (a lo mejor recién actualizado) truena al armarse: vuelve al último que funcionó
		warn("[EggHunter] El diseño falló al armarse (" .. tostring(uiRes) .. "), pruebo el último que funcionó")
		pcall(function()
			if not isfile(H.UI_GOOD) then return end
			local srcG = readfile(H.UI_GOOD)
			local fnG = type(srcG) == "string" and type(loadstring) == "function" and loadstring(srcG)
			if not fnG then return end
			local okM, builder = pcall(fnG)
			if not (okM and type(builder) == "function") then return end
			local okB, resB = pcall(builder, uiOpts)
			if okB then
				okUI, uiRes = true, resB
				writefile(C.UI_FILE, srcG) -- el bueno vuelve a ser el principal
			end
		end)
	end
	if not okUI then error(uiRes, 0) end -- lo atrapa __run y reintenta
	H.ui = uiRes
	-- este diseño funcionó: queda como "último bueno"
	if canFile then
		pcall(function()
			local cur = isfile(C.UI_FILE) and readfile(C.UI_FILE) or nil
			if cur and (not isfile(H.UI_GOOD) or readfile(H.UI_GOOD) ~= cur) then writefile(H.UI_GOOD, cur) end
		end)
	end
end
pcall(function() H.ui.Gui.ResetOnSpawn = false end) -- que reaparecer el personaje no destruya la ventana
H.uiWrapped, H.uiWarned = {}, {}
local UI = setmetatable({}, {
	__index = function(_, k)
		if type(H.ui[k]) ~= "function" then return H.ui[k] end
		local w = H.uiWrapped[k]
		if not w then
			w = function(...)
				local ok, res = pcall(H.ui[k], ...)
				if ok then return res end
				if not H.uiWarned[k] then
					H.uiWarned[k] = true
					warn("[EggHunter] error en la interfaz (" .. tostring(k) .. "):", res)
				end
				if k == "alive" then return true end -- si no se puede saber, se sigue trabajando
				return nil
			end
			H.uiWrapped[k] = w
		end
		return w
	end,
	__newindex = function(_, k, v) H.ui[k] = v end,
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

-- (v4.9) ¿Esta zona entra en los avisos? Solo se bloquean las zonas viejas de C.NO_NOTIFY_AREAS.
local function areaAllowed(e)
	local norm = tostring(e.area or ""):lower():gsub("[^%a]", "")
	for _, key in ipairs(C.ALWAYS_NOTIFY_AREAS) do
		if norm:find(key, 1, true) then return true end
	end
	for _, key in ipairs(C.NO_NOTIFY_AREAS) do
		if norm:find(key, 1, true) then return false end
	end
	return true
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
--==================================================
local eggs, sortIndex = {}, 1
local isLoading, autoRefresh = false, true
local radarOn = C.RELAY_CONFIGURED
_G.EggHunterSent = _G.EggHunterSent or {}
local sentUids, sending = _G.EggHunterSent, false

-- Esta instancia toma el control y detiene a la anterior (en este orden, para el restore del render)
local INSTANCE_ID = {}
local previousInstance = _G.EggHunterInstance
_G.EggHunterInstance = INSTANCE_ID
if type(previousInstance) == "table" and type(previousInstance.stop) == "function" then
	pcall(previousInstance.stop)
end
INSTANCE_ID.stop = function()
	pcall(function() if UI and UI.Gui then UI.Gui:Destroy() end end)
end

local connections = {}

local scannedOnce = false
local state = { autoHop = false, visited = {}, bad = {}, huntActive = false }
local cycleSamples = {}
local saveState, pullEggs, commitEggs, cyclePhase

local lastScan = { at = 0 }
local lastCount, lastGrowAt = 0, 0
local invoking = false
local scanDelay = C.ARRIVAL_SCAN_DELAY
local failStreak = 0
local goodScans = 0 -- escaneos buenos desde que entré a este servidor

-- Modo actual del bot (para el latido y para el descanso ligero)
local botMode = "hunting"  -- idle | hopping | hunting | calibrating | resting | holding
local restMode = false     -- true = descansando y todavía falta para la renovación

local lastScanMsg = "Preparando..."
local radarStatus, radarStatusUntil = "", 0
local radarBlockedUntil = 0

local rareConfirmCount = 0
local dryCount = 0
local confirmedScanRevision = -1
local scanRevision = 0

local lastSubtitle
local function refreshSubtitle()
	local text = (radarStatus ~= "" and os.clock() < radarStatusUntil) and radarStatus or lastScanMsg
	if text == lastSubtitle then return end
	lastSubtitle = text
	UI.setSubtitle(text)
end

local function setRadarStatus(text, seconds)
	radarStatus = text
	radarStatusUntil = os.clock() + seconds
	refreshSubtitle()
end

if C.RELAY_KEY_MISSING then
	setRadarStatus("Radar apagado: falta RELAY_KEY", 60)
end

--==================================================
-- BAJO CONSUMO
--==================================================
local renderLowered = false
local function applyLowPower()
	if not C.LOW_POWER_MODE then return end
	renderLowered = true
	pcall(function() RunService:Set3dRenderingEnabled(false) end)
	if type(setfpscap) == "function" then pcall(setfpscap, C.FPS_CAP) end
end

local function restoreRender()
	if not renderLowered then return end
	renderLowered = false
	pcall(function() RunService:Set3dRenderingEnabled(true) end)
	if type(setfpscap) == "function" then pcall(setfpscap, 60) end
end

--==================================================
-- RENDER
--==================================================
local function render()
	local best, availableCount = nil, 0
	for _, e in ipairs(eggs) do
		if e.status ~= "unavailable" then
			availableCount += 1
			if not best or e.moneyRaw > best.moneyRaw then best = e end
		end
	end

	local total = #eggs
	local blocked = total - availableCount
	local shown = math.min(total, C.MAX_CARDS)
	UI.setStats(
		tostring(availableCount),
		best and ("$" .. formatMoney(best.moneyRaw) .. "/s") or "—",
		string.format("Top %d de %d%s", shown, total, blocked > 0 and (" • " .. blocked .. " no disp.") or ""),
		total == 0
	)
	UI.setSort(sortIndex)

	if UI.minimized or UI.lite then return end -- en modo lite no hay tarjetas: me ahorro ordenar y dibujar

	local sorted = table.clone(eggs)
	table.sort(sorted, SORTS[sortIndex].compare)
	UI.renderCards(table.move(sorted, 1, shown, 1, {}))
end

UI.onSort = function(i)
	sortIndex = i
	render()
end
UI.onMinimize = function(minimized)
	if not minimized then render() end
end

--==================================================
-- DATOS DEL SERVIDOR
--==================================================
local snapshotRemote
local lastFullSearch = 0

local function rememberRemote(remote)
	snapshotRemote = remote
	-- Aprende en qué PlaceId está el juego de huevos (para no correr en otros juegos)
	if state.placeId ~= game.PlaceId then
		state.placeId = game.PlaceId
		saveState()
	end
	return remote
end

local function getSnapshotRemote()
	if snapshotRemote and snapshotRemote.Parent then return snapshotRemote end
	snapshotRemote = nil

	local okP, direct = pcall(function()
		return ReplicatedStorage.Packages.Networking:FindFirstChild("RF/EggWorld/AskFieldEggSnapshot")
	end)
	if okP and direct and direct:IsA("RemoteFunction") then
		return rememberRemote(direct)
	end

	local target = ReplicatedStorage:FindFirstChild("AskFieldEggSnapshot", true)
	if target and target:IsA("RemoteFunction") then
		return rememberRemote(target)
	end

	if os.clock() - lastFullSearch < 20 then return nil end
	lastFullSearch = os.clock()
	for _, obj in ipairs(game:GetDescendants()) do
		if obj:IsA("RemoteFunction") and string.find(string.lower(obj.Name), "eggsnapshot", 1, true) then
			return rememberRemote(obj)
		end
	end
end

local stuckInvokes, lastStuckAt = 0, 0 -- llamadas al servidor que nunca respondieron

local function invokeSnapshot(remote, timeout)
	local done, ok, data = runWithTimeout(timeout, function()
		return remote:InvokeServer()
	end, function()
		-- la respuesta llegó tarde: ya no está "atascada"
		stuckInvokes = math.max(stuckInvokes - 1, 0)
	end)
	if not done then
		stuckInvokes += 1
		lastStuckAt = os.clock()
	end
	return done, ok, data
end

--==================================================
-- CICLO DE RENOVACIÓN
--==================================================
function cyclePhase()
	local offset
	if C.CYCLE_MODE == "auto" then
		offset = state.cycleOffset
	elseif C.CYCLE_MODE == "reloj" then
		offset = C.CYCLE_OFFSET
	end
	if not offset then return nil end
	return (serverClock() - offset) % C.CYCLE_SECONDS
end

local function cycleBlocksNotify()
	local phase = cyclePhase()
	if not phase then return false end
	local remaining = C.CYCLE_SECONDS - phase
	if remaining < C.NOTIFY_MIN_REMAINING then
		return true, "renovación en " .. math.ceil(remaining) .. "s"
	end
	if phase < C.NOTIFY_RENEW_SETTLE then
		return true, "renovación en curso"
	end
	return false
end

local lastEggKeys
local function trackChanges(list)
	-- Ya calibrado: no hace falta comparar listas en cada escaneo
	if state.cycleOffset ~= nil and not C.CYCLE_DEBUG then
		lastEggKeys = nil
		return
	end
	local current, newCount = {}, 0
	for _, e in ipairs(list) do
		local k = eggKey(e)
		current[k] = true
		if lastEggKeys and not lastEggKeys[k] then newCount += 1 end
	end

	if lastEggKeys and newCount > 0 then
		local phase = serverClock() % C.CYCLE_SECONDS

		if C.CYCLE_DEBUG then
			print(string.format("[EggHunter] +%d huevos nuevos | hora UTC %s | seg%%%d = %d",
				newCount, os.date("!%H:%M:%S", math.floor(serverClock())), C.CYCLE_SECONDS, math.floor(phase)))
		end

		if C.CYCLE_MODE == "auto" and state.cycleOffset == nil and newCount >= C.MIN_NEW_FOR_SAMPLE then
			table.insert(cycleSamples, phase)
			if #cycleSamples > 20 then table.remove(cycleSamples, 1) end
			saveState()

			for _, anchor in ipairs(cycleSamples) do
				local n, earliest = 0, anchor
				for _, other in ipairs(cycleSamples) do
					if (other - anchor) % C.CYCLE_SECONDS <= 20 then n += 1 end
					if (anchor - other) % C.CYCLE_SECONDS <= 20 then earliest = other end
				end
				if n >= 3 then
					state.cycleOffset = math.floor((earliest - 5) % C.CYCLE_SECONDS)
					table.clear(cycleSamples)
					saveState()
					print("[EggHunter] Ciclo calibrado: huevos nuevos en el segundo " .. state.cycleOffset .. " de cada " .. C.CYCLE_SECONDS .. "s")
					break
				end
			end
		end
	end
	lastEggKeys = current
end

--==================================================
-- ESCANEO
--==================================================
local function buildList(records)
	local fresh, now = {}, serverClock()
	for _, egg in pairs(records) do
		if type(egg) == "table" then
			if C.VALIDATION_DEBUG and egg.State == nil and not _G.EggDbgDone then
				_G.EggDbgDone = true
				local parts = {}
				for k, v in pairs(egg) do
					parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
				end
				print("[EggHunter] huevo sin State:", table.concat(parts, ", "))
			end

			local okEgg, built = pcall(buildEgg, egg, now)
			if okEgg then
				if built.status == "unknown" and C.DROP_UNKNOWN_STATE then
					if C.VALIDATION_DEBUG then
						print("[EggHunter] ignorado (sin estado válido):", built.name, tostring(built.uid), built.reason)
					end
				else
					fresh[#fresh + 1] = built
				end
			else
				warn("[EggHunter] huevo ignorado:", built)
			end
		end
	end
	return fresh
end

local function pullEggsRaw(timeout)
	local remote = getSnapshotRemote()
	if not remote then return nil, "No se encontró AskFieldEggSnapshot" end

	if stuckInvokes >= 3 and os.clock() - lastStuckAt < 20 then
		return nil, "El servidor no responde al escaneo"
	end

	local done, ok, data = invokeSnapshot(remote, timeout)
	if not done then return nil, "El servidor tardó demasiado" end
	if not ok or type(data) ~= "table" then
		snapshotRemote = nil
		return nil, "Respuesta inválida del servidor"
	end

	if C.VALIDATION_DEBUG and not _G.EggDbgSnap then
		_G.EggDbgSnap = true
		local keys = {}
		for k, v in pairs(data) do
			keys[#keys + 1] = tostring(k) .. "=" .. (type(v) == "table" and "table" or tostring(v))
		end
		print("[EggHunter] snapshot:", table.concat(keys, ", "))
	end

	return buildList(data.Records or data.records or data)
end

function pullEggs(timeout)
	local waited = 0
	while invoking and waited < timeout do
		waited += task.wait(0.05)
	end
	if invoking then return nil, "otro escaneo sigue en curso" end

	invoking = true
	local okRun, list, err = pcall(pullEggsRaw, timeout)
	invoking = false

	if not okRun then
		warn("[EggHunter] error al escanear:", list)
		return nil, "Error al escanear (mira la consola)"
	end
	if not list then return nil, err end

	lastScan.at = os.clock()
	scanRevision += 1
	return list
end

local lastListSig
local function listSignature(list)
	local parts = table.create(#list)
	for i, e in ipairs(list) do
		parts[i] = eggKey(e) .. "|" .. e.version .. "|" .. e.status .. "|"
			.. (e.age and math.floor(e.age / 10) or "-") .. "|" .. math.floor(e.moneyRaw)
	end
	table.sort(parts)
	return table.concat(parts, ";")
end

function commitEggs(list)
	pcall(trackChanges, list)
	if lastCount > 0 and #list > lastCount then lastGrowAt = os.clock() end
	lastCount = #list
	eggs = list
	scannedOnce = true

	local sig = listSignature(list)
	if sig ~= lastListSig then
		lastListSig = sig
		render()
	end
end

--==================================================
-- RADAR (AVISOS AL WORKER)
--==================================================
local function post(url, payload)
	local res = safeRequest({
		Url = url,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode(payload),
	})
	if not res then return false, 0, "sin respuesta" end
	local code = res.StatusCode or 0
	local success = res.Success
	if success == nil then success = code ~= 0 and code < 300 end
	return success, code, tostring(res.Body or "")
end

-- Links para entrar a ESTE servidor exacto.
local function buildJoinLinks()
	local jobId = game.JobId
	if type(jobId) ~= "string" or jobId == "" then return nil, nil end
	local placeId = math.floor(game.PlaceId)
	return
		string.format("https://www.roblox.com/games/start?placeId=%d&gameInstanceId=%s", placeId, jobId),
		string.format("roblox://experiences/start?placeId=%d&gameInstanceId=%s", placeId, jobId)
end

local function buildRelayEgg(e)
	local webLink, deepLink = buildJoinLinks()
	local phase = cyclePhase()
	return {
		uid = tostring(e.uid),
		name = e.name,
		rarity = e.rarity.name,
		value = "$" .. e.money .. "/s",
		valueRaw = e.moneyRaw,
		scale = string.format("x%.2f", e.scale),
		area = tostring(e.area),
		mutations = table.concat(e.mutList, ", "),
		jobId = game.JobId,
		placeId = tostring(game.PlaceId),
		joinUrl = webLink,
		deepLink = deepLink,
		players = #Players:GetPlayers(),
		maxPlayers = Players.MaxPlayers,
		cycleEndsAt = phase and math.floor(serverClock() + (C.CYCLE_SECONDS - phase)) or nil,
		state = e.state or "unknown",
		version = e.version,
		validatedAt = serverClock(),
	}
end

local function sendBatch(batch, force)
	local chunk = {}
	for _, e in ipairs(batch) do table.insert(chunk, buildRelayEgg(e)) end
	return post(C.RELAY_URL, { key = C.RELAY_KEY, botId = BOT_ID, force = force == true, eggs = chunk })
end

local function sendErrorText(code)
	if code == 403 then return "clave incorrecta (403)" end
	if code == 429 then return "límite del Worker (429)" end
	if code == 502 then return "el Worker no pudo publicar el aviso (502)" end
	if code == 500 then return "error interno del Worker (500)" end
	if code == 400 then return "petición inválida (400)" end
	if code == 0 then return "sin respuesta del Worker" end
	return "error " .. tostring(code)
end

local function revalidate(candidates, skipSettle)
	if not skipSettle and C.REVALIDATE_SETTLE > 0 then task.wait(C.REVALIDATE_SETTLE) end
	local list, err = pullEggs(C.REVALIDATE_TIMEOUT)
	if not list then return nil, err or "sin datos frescos" end
	pcall(commitEggs, list)

	local byUid = {}
	for _, e in ipairs(list) do byUid[tostring(e.uid)] = e end

	local valid = {}
	for _, old in ipairs(candidates) do
		local now = byUid[tostring(old.uid)]
		local why
		if not now then
			why = "ya no está en el servidor"
		elseif now.version ~= old.version then
			why = string.format("cambió (v%d -> v%d)", old.version, now.version)
		elseif not isNotifiable(now) then
			why = now.reason or "no disponible"
		end
		if why then
			if C.VALIDATION_DEBUG then
				print(string.format("[EggHunter] descartado antes de avisar: %s (%s) -> %s", old.name, tostring(old.uid), why))
			end
		else
			table.insert(valid, now)
		end
	end
	return valid
end

local function deliver(pending)
	local sent, discarded = 0, 0
	local i = 1
	while i <= #pending do
		local candidates = {}
		for n = i, math.min(i + 9, #pending) do
			table.insert(candidates, pending[n])
		end
		i += 10

		if _G.EggHunterInstance ~= INSTANCE_ID then
			return sent, false, 0, "", discarded, "otra instancia tomó el control"
		end
		local blocked, why = cycleBlocksNotify()
		if blocked then return sent, false, 0, "", discarded, why end

		local valid, verr = revalidate(candidates)
		if not valid then return sent, false, 0, "", discarded, verr end
		discarded += #candidates - #valid

		local claimed = {}
		for _, e in ipairs(valid) do
			local k = notifyKey(e)
			if not sentUids[k] then
				sentUids[k] = true
				table.insert(claimed, e)
			end
		end

		if #claimed > 0 then
			local okSend, code, body = sendBatch(claimed, false)
			if not okSend then
				-- Si falló (incluso sin respuesta) se libera para reintentar; el Worker deduplica
				for _, e in ipairs(claimed) do sentUids[notifyKey(e)] = nil end
				return sent, true, code, body, discarded
			end
			sent += #claimed
			if i <= #pending then task.wait(1.5) end
		end
	end
	return sent, false, 0, "", discarded
end

local function isAutoNotifyCandidate(e)
	return C.NOTIFY_RARITIES[e.rarity.name] and e.moneyRaw >= C.MIN_NOTIFY_VALUE
		and areaAllowed(e) and isNotifiable(e) and not sentUids[notifyKey(e)]
end

local warnedUnknownRarity = {}

local function notifyRadar(list)
	if not radarOn or not C.RELAY_CONFIGURED or not httpRequest or sending then return end
	if _G.EggHunterInstance ~= INSTANCE_ID then return end
	if game.JobId == "" then return end -- sin JobId no hay link válido
	if os.clock() < radarBlockedUntil then return end

	local blocked, why = cycleBlocksNotify()
	if blocked then
		setRadarStatus("Radar en pausa: " .. why, 6)
		return
	end

	local pending, unknownNames = {}, {}
	for _, e in ipairs(list) do
		if isAutoNotifyCandidate(e) then
			table.insert(pending, e)
		elseif e.rarity == UNKNOWN_RARITY then
			unknownNames[e.name] = true
		end
	end

	local unknownList = {}
	for name in pairs(unknownNames) do table.insert(unknownList, name) end
	local unknownNote = ""
	if #unknownList > 0 then
		table.sort(unknownList)
		unknownNote = " • sin rareza: " .. table.concat(unknownList, ", ")
		local newNames = {}
		for _, n in ipairs(unknownList) do
			if not warnedUnknownRarity[n] then
				warnedUnknownRarity[n] = true
				newNames[#newNames + 1] = n
			end
		end
		if #newNames > 0 then
			warn("[EggHunter] huevos sin rareza (faltan en precios.lua):", table.concat(newNames, ", "))
		end
	end

	if #pending == 0 then
		if unknownNote ~= "" then setRadarStatus("Radar: nada nuevo" .. unknownNote, 10) end
		return
	end
	table.sort(pending, function(a, b)
		if a.priority == b.priority then return tostring(a.uid) < tostring(b.uid) end
		return a.priority > b.priority
	end)

	sending = true
	task.spawn(function()
		local okRun, sent, failed, failCode, failBody, discarded, verr = pcall(deliver, pending)
		sending = false

		if not okRun then
			warn("[EggHunter] error en avisos:", sent)
			return
		end

		local discardNote = (discarded or 0) > 0 and string.format(" • %d descartado(s): ya no disponibles", discarded) or ""
		if failed then
			local block = (failCode == 403 or failCode == 400 or failCode == 500) and 300 or 60
			radarBlockedUntil = os.clock() + block
			warn("[EggHunter] aviso automático falló:", failCode, failBody)
			setRadarStatus(string.format("Radar falló: %s • reintento en %ds", sendErrorText(failCode), block), block)
		elseif verr then
			setRadarStatus("Radar: no pude validar (" .. tostring(verr) .. "), reintento pronto" .. discardNote, 10)
		else
			setRadarStatus(string.format("Radar: %d aviso(s) enviado(s)", sent) .. discardNote .. unknownNote, 15)
		end
	end)
end

--==================================================
-- ESCANEO AUTOMÁTICO
--==================================================
local loadingSince = 0

-- Un escaneo completo. Devuelve la lista (o nil). Puede lanzar error: loadEggs lo atrapa.
local function scanOnce(manual)
	local list, err = pullEggs(10)
	local msg

	if list then
		local okC, errC = pcall(commitEggs, list)
		if okC then
			local free = 0
			for _, e in ipairs(list) do
				if e.status ~= "unavailable" then free += 1 end
			end
			msg = manual == true
				and string.format("Actualizado %s  •  %d huevos (%d disp.)", os.date("%H:%M:%S"), #list, free)
				or string.format("En vivo  •  %d huevos (%d disp.)", #list, free)
			failStreak = (#list == 0) and (failStreak + 1) or 0
		else
			warn("[EggHunter] error al mostrar huevos:", errC)
			msg = "Error al escanear (mira la consola)"
			list = nil
			failStreak += 1
		end
	else
		msg = err or "Error al escanear"
		failStreak += 1
	end

	if not list and #eggs > 0 and os.clock() - lastScan.at > C.STALE_CLEAR_SECONDS then
		eggs = {}
		lastCount = 0
		lastListSig = nil
		pcall(render)
	end

	-- Ritmo del siguiente escaneo: reintento rápido si falló, rápido justo después de llegar, normal después
	if list then goodScans += 1 end
	if failStreak > 0 and failStreak <= 4 then
		scanDelay = C.FAST_RETRY_SECONDS
	elseif goodScans < C.ARRIVAL_FAST_SCANS then
		scanDelay = C.ARRIVAL_SCAN_DELAY
	else
		scanDelay = C.AUTO_REFRESH_SECONDS
	end

	lastScanMsg = msg
	return list
end

local function loadEggs(manual)
	if isLoading and os.clock() - loadingSince < 30 then return end
	isLoading = true
	loadingSince = os.clock()
	if manual == true then
		UI.setRefreshing(true)
		lastScanMsg = "Actualizando..."
		refreshSubtitle()
	end

	task.spawn(function()
		local okRun, list = pcall(scanOnce, manual)
		-- Pase lo que pase, se libera el candado (antes un error lo dejaba pegado 30 s)
		isLoading = false
		if manual == true then pcall(UI.setRefreshing, false) end

		if not okRun then
			warn("[EggHunter] error en el escaneo:", list)
			lastScanMsg = "Error al escanear (mira la consola)"
			failStreak += 1
			scanDelay = C.FAST_RETRY_SECONDS
			list = nil
		end
		pcall(refreshSubtitle)

		if list then
			local okN, errN = pcall(notifyRadar, list)
			if not okN then warn("[EggHunter] error en avisos:", errN) end
		end
	end)
end

--==================================================
-- SALTO DE SERVIDOR
--==================================================
local hopping = false
local hopRetryAt = 0
local badServers = {}
local teleportFails = 0
local lastTeleportAt = 0
local fastRetry = false
local currentTarget = nil
local hopToken = 0
local hopStage, hopStartedAt = "idle", 0 -- "pick" = buscando servidor, "teleport" = ya mandé el teleport

-- (v4.7) Marca un servidor como malo y lo recuerda en el archivo de estado: el script se reinicia en cada
-- salto y antes se olvidaba de los servidores que ya habían fallado.
function H.markBad(id)
	if not id then return end
	badServers[id] = os.clock()
	state.bad = state.bad or {}
	state.bad[id] = os.time()
	saveState()
end

local function isBad(id)
	local t = badServers[id]
	if t and os.clock() - t < C.BAD_SERVER_TTL then return true end
	badServers[id] = nil
	local tb = state.bad and state.bad[id]
	if tb and os.time() - tb < C.BAD_SERVER_TTL then return true end
	return false
end

--==================================================
-- CLAIM MULTI-BOT
--==================================================
local function claimServer(serverId)
	if not C.CLAIM_ENABLED or not httpRequest or C.RELAY_URL == "" then return true end
	local res = safeRequest({
		Url = C.RELAY_URL .. "/api/claim",
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode({
			key = C.RELAY_KEY,
			serverId = tostring(serverId),
			botId = BOT_ID,
			ttl = C.CLAIM_TTL,
		}),
	}, 8)
	if not res then return true end
	local code = res.StatusCode or 0
	if code == 200 then return true end
	if code == 409 then return false end
	if code == 404 or code == 405 then
		C.CLAIM_ENABLED = false
		print("[EggHunter] Worker sin /api/claim → solo jitter multi-bot")
		return true
	end
	return true
end

local function releaseServer(serverId)
	if not C.CLAIM_ENABLED or not httpRequest or C.RELAY_URL == "" or not serverId then return end
	task.spawn(safeRequest, {
		Url = C.RELAY_URL .. "/api/claim/release",
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode({
			key = C.RELAY_KEY,
			serverId = tostring(serverId),
			botId = BOT_ID,
		}),
	}, 8)
end

-- Guardado con "debounce": agrupa escrituras. saveState(true) escribe de inmediato.
local saveDirty, saveScheduled = false, false
function saveState(immediate)
	if not canFile then return end
	if immediate == true then
		saveDirty = false
		pcall(function() writefile(C.SAVE_FILE, HttpService:JSONEncode(state)) end)
		return
	end
	saveDirty = true
	if saveScheduled then return end
	saveScheduled = true
	task.delay(C.SAVE_DEBOUNCE, function()
		saveScheduled = false
		if saveDirty then saveState(true) end
	end)
end

local function loadState()
	if canFile then
		pcall(function()
			do
				local d = H.readState()
				if type(d) == "table" then
					state.autoHop = d.autoHop == true
					local sameCycle = d.cycleSeconds == C.CYCLE_SECONDS and not C.CYCLE_RESET
					if type(d.cycleOffset) == "number" and sameCycle then
						state.cycleOffset = d.cycleOffset
					end
					if type(d.samples) == "table" and sameCycle then
						for _, v in ipairs(d.samples) do
							if type(v) == "number" then table.insert(cycleSamples, v) end
						end
					end
					if type(d.visited) == "table" then state.visited = d.visited end
					if type(d.bad) == "table" then
						for id, t in pairs(d.bad) do
							if type(id) == "string" and type(t) == "number" then state.bad[id] = t end
						end
					end
					if type(d.serverList) == "table" and type(d.serverListAt) == "number" then
						state.serverList, state.serverListAt = d.serverList, d.serverListAt
					end
					if type(d.blockedUntil) == "number" then state.blockedUntil = d.blockedUntil end
					if type(d.pickedId) == "string" then state.pickedId = d.pickedId end
					if type(d.placeId) == "number" then state.placeId = d.placeId end
					if type(d.pricesAt) == "number" then state.pricesAt = d.pricesAt end
					state.huntActive = false
					if type(d.huntLastRare) == "number" then state.huntLastRare = d.huntLastRare end
					if type(d.rareCycleStart) == "number" then state.rareCycleStart = d.rareCycleStart end
				end
			end
		end)
	end

	state.samples = cycleSamples
	state.cycleSeconds = C.CYCLE_SECONDS
	local now = os.time()
	for id, t in pairs(state.visited) do
		if type(t) ~= "number" or now - t > C.VISITED_TTL then state.visited[id] = nil end
	end
	for id, t in pairs(state.bad) do
		if type(t) ~= "number" or now - t > C.BAD_SERVER_TTL then state.bad[id] = nil end
	end
	state.visited[game.JobId] = now
	saveState()
end
loadState()

-- Marco este servidor como ocupado para que otros bots no entren.
-- Si llegué por /api/claim/pick, el Worker ya lo reservó antes del salto: no se repite.
if game.JobId ~= "" then
	if state.pickedId == game.JobId then
		state.pickedId = nil
		saveState()
	else
		task.spawn(claimServer, game.JobId)
	end
end

-- Refresca precios.lua en segundo plano (se usa en el próximo arranque, o sea, en el próximo salto)
task.spawn(function()
	if not canFile or os.time() - (state.pricesAt or 0) < C.PRICE_REFRESH_SECONDS then return end
	task.wait(8)
	local src = fetchText(C.BASE_URL .. "precios.lua", 2)
	if src and type(loadstring) == "function" and loadstring(src) then
		pcall(writefile, "precios.lua", src)
		state.pricesAt = os.time()
		saveState()
	end
end)

local function applyHopState()
	UI.setAutoHop(state.autoHop)
	if not state.autoHop then setHop("Salto automático apagado") end
end

local serverCache, cacheAt = {}, 0
local rateLimitHits = 0
local fetchBlockedUntil = 0
local fetching = false
local sortFlip = false
local pickFails = 0

local function setCache(list)
	serverCache, cacheAt = list, os.clock()
	state.serverList, state.serverListAt = list, os.time()
	saveState()
end

if type(state.serverList) == "table" and type(state.serverListAt) == "number"
	and os.time() - state.serverListAt < C.CACHE_SECONDS then
	serverCache = state.serverList
	cacheAt = os.clock() - (os.time() - state.serverListAt)
else
	state.serverList, state.serverListAt = nil, nil
end
if type(state.blockedUntil) == "number" and state.blockedUntil > os.time() then
	fetchBlockedUntil = os.clock() + (state.blockedUntil - os.time())
end

local function inRange(s)
	local n = s.playing or 0
	return n >= C.MIN_PLAYERS and n <= C.MAX_PLAYERS_PREF
end

local function usable(s)
	local n = s.playing or 0
	-- (v4.7) un servidor con 0 jugadores casi siempre está cerrándose y no contesta (error 279): nunca
	return n >= C.MIN_PLAYERS and n <= C.MAX_PLAYERS_HARD and (s.maxPlayers or 0) - n >= C.MIN_FREE_SLOTS
end

-- Pide la lista al Worker (una sola consulta a Roblox para todos los bots).
-- Devuelve: lista | nil, error, reintentarEn
local workerListOn = true
local warnedWorkerList = false
local function fetchServersFromWorker()
	local res = safeRequest({
		Url = C.RELAY_URL .. "/api/servers",
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode({
			key = C.RELAY_KEY,
			botId = BOT_ID,
			placeId = tostring(game.PlaceId),
			sort = sortFlip and "Desc" or "Asc",
			maxPlaying = C.MAX_PLAYERS_HARD,
		}),
	}, 15)
	if not res then return nil, "sin respuesta del Worker" end

	local code = res.StatusCode or 0
	if code == 404 or code == 405 then
		workerListOn = false
		print("[EggHunter] Worker sin /api/servers → lista directa de Roblox")
		return nil, "off"
	end

	local okJ, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
	if not okJ or type(data) ~= "table" then data = {} end

	if code == 503 then
		-- Roblox limitó al Worker y no hay lista guardada reciente
		return nil, "limit", tonumber(data.retryIn)
	end
	if code == 429 then return nil, "limit", 10 end
	if code ~= 200 or type(data.servers) ~= "table" then
		return nil, "Worker respondió " .. tostring(code)
	end

	local list = {}
	for _, s in ipairs(data.servers) do
		if type(s) == "table" and type(s[1]) == "string" then
			local item = { id = s[1], playing = tonumber(s[2]) or 0, maxPlayers = tonumber(s[3]) or 0 }
			if usable(item) then list[#list + 1] = item end
		end
	end
	if not warnedWorkerList then
		warnedWorkerList = true
		print(string.format("[EggHunter] Lista de servidores vía Worker (%d libres de %s)", #list, tostring(data.total)))
	end
	return list
end

local function fetchServers()
	if C.WORKER_SERVERS and workerListOn and C.RELAY_CONFIGURED and httpRequest then
		local wlist, werr, wretry = fetchServersFromWorker()
		if wlist then return wlist end
		if werr ~= "off" and not C.WORKER_FALLBACK then
			return {}, werr, wretry
		end
		-- el Worker no pudo: se intenta directo con Roblox (otra IP, otro límite)
	end

	local list, cursor, good = {}, nil, 0
	for _ = 1, C.HOP_PAGES do
		local url = string.format(
			"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&excludeFullGames=true&limit=100",
			game.PlaceId, sortFlip and "Desc" or "Asc"
		)
		if cursor then url = url .. "&cursor=" .. HttpService:UrlEncode(cursor) end

		local res = safeRequest({ Url = url, Method = "GET" })
		if not res then
			return list, "no se pudo consultar la lista"
		end
		if res.StatusCode == 429 then
			local h = res.Headers
			return list, "limit", h and tonumber(h["retry-after"] or h["Retry-After"])
		end

		local okJson, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
		if not okJson or type(data) ~= "table" or type(data.data) ~= "table" then
			return list, "respuesta inválida de Roblox"
		end
		for _, s in ipairs(data.data) do
			if usable(s) then
				table.insert(list, { id = s.id, playing = s.playing, maxPlayers = s.maxPlayers })
				if inRange(s) then good += 1 end
			end
		end
		if good >= 15 then break end

		cursor = data.nextPageCursor
		if not cursor then break end
		task.wait(1.2)
	end
	return list
end

local function refreshList(force)
	if fetching or not httpRequest then return end
	if os.clock() < fetchBlockedUntil then return end
	if not force and #serverCache > 0 and os.clock() - cacheAt < C.LIST_MAX_AGE then return end

	fetching = true
	local okRun, list, err, retryAfter = pcall(fetchServers)
	fetching = false
	if not okRun then
		warn("[EggHunter] error al pedir servidores:", list)
		return
	end

	if err == "limit" then
		rateLimitHits += 1
		local wait = retryAfter and math.clamp(retryAfter + 2, 5, 180) or math.min(20 * rateLimitHits, 180)
		fetchBlockedUntil = os.clock() + wait
		state.blockedUntil = os.time() + wait
		saveState()
		if #list > 0 then setCache(list) end
	elseif #list > 0 then
		rateLimitHits = 0
		setCache(list)
	end
end

local function prefetchList()
	if fetching then return end
	if #serverCache > 0 and os.clock() - cacheAt < C.LIST_MAX_AGE then return end
	task.spawn(refreshList)
end

local TIERS = {
	function(s) return not state.visited[s.id] and (s.playing or 0) >= C.PREFER_MIN_PLAYERS and inRange(s) end,
	function(s) return not state.visited[s.id] and inRange(s) end,
	function(s) return not state.visited[s.id] end,
	function(s) return true end, -- (todos pasan por usable(): ninguno está vacío)
}

-- Reserva un servidor de la lista (ya ordenada por preferencia).
-- Devuelve: servidor, error, reservado
local function claimPick(list)
	if not C.CLAIM_ENABLED or not httpRequest or C.RELAY_URL == "" then return list[1] end

	if C.PICK_ENABLED then
		local ids = {}
		for i = 1, math.min(#list, C.PICK_BATCH) do ids[i] = list[i].id end

		local res = safeRequest({
			Url = C.RELAY_URL .. "/api/claim/pick",
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode({ key = C.RELAY_KEY, botId = BOT_ID, ids = ids, ttl = C.CLAIM_TTL }),
		}, 10)
		if not res then
			return list[1] -- sin respuesta: no bloqueo el salto
		end

		local code = res.StatusCode or 0
		if code == 200 then
			local okJ, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
			if okJ and type(data) == "table" and type(data.serverId) == "string" then
				for _, s in ipairs(list) do
					if s.id == data.serverId then return s, nil, true end
				end
				return { id = data.serverId, playing = 0, maxPlayers = 0 }, nil, true
			end
			return list[1]
		elseif code == 409 then
			-- todos reclamados por otros bots: los evito ~2 min
			for _, id in ipairs(ids) do badServers[id] = os.clock() - C.BAD_SERVER_TTL + 120 end
			return nil, "todos los candidatos están reclamados por otros bots"
		elseif code == 404 or code == 405 then
			C.PICK_ENABLED = false
			print("[EggHunter] Worker sin /api/claim/pick → claim individual")
		else
			return list[1] -- error temporal del Worker (403, 429, 5xx): sigo sin claim
		end
	end

	-- Respaldo (Worker antiguo): claim de uno en uno
	for i = 1, math.min(#list, 6) do
		if claimServer(list[i].id) then return list[i], nil, true end
		badServers[list[i].id] = os.clock() - C.BAD_SERVER_TTL + 120
	end
	return nil, "servidor reclamado por otro bot"
end

local function pickServer()
	local waited = 0
	while fetching and waited < 15 do waited += task.wait(0.2) end
	refreshList()

	if #serverCache == 0 then
		if os.clock() < fetchBlockedUntil then
			return nil, string.format("Roblox limitó las consultas (%ds)", math.ceil(fetchBlockedUntil - os.clock()))
		end
		return nil, "Roblox no devolvió servidores"
	end

	-- Lista ordenada por preferencia: cada nivel mezclado al azar
	local ordered, seen = {}, {}
	for _, accept in ipairs(TIERS) do
		local pool = {}
		for _, s in ipairs(serverCache) do
			if not seen[s.id] and s.id ~= game.JobId and not isBad(s.id) and usable(s) and accept(s) then
				pool[#pool + 1] = s
			end
		end
		for i = #pool, 2, -1 do
			local j = math.random(i)
			pool[i], pool[j] = pool[j], pool[i]
		end
		for _, s in ipairs(pool) do
			seen[s.id] = true
			ordered[#ordered + 1] = s
		end
		if #ordered >= C.PICK_BATCH then break end
	end

	if #ordered == 0 then
		serverCache = {}
		state.serverList = nil
		sortFlip = not sortFlip
		return nil, "Sin servidores de " .. C.MIN_PLAYERS .. "-" .. C.MAX_PLAYERS_HARD .. " jugadores, pido otra lista"
	end

	local server, err, claimed = claimPick(ordered)
	if not server then return nil, err or "Todos los servidores están reclamados" end

	for i, s in ipairs(serverCache) do
		if s.id == server.id then
			table.remove(serverCache, i)
			break
		end
	end
	return server, nil, claimed
end

-- Cuerpo del salto (corre protegido con pcall dentro de hopServer)
local function doHop(myToken)
	local useRandom = C.HOP_MODE == "random"
	local server

	if not useRandom then
		setHop("Buscando servidor...", THEME.Cyan)
		local err, claimed
		server, err, claimed = pickServer()

		-- Si el vigilante reinició este salto mientras esperaba, suelto la reserva y salgo
		if hopToken ~= myToken then
			if server and claimed then releaseServer(server.id) end
			return
		end

		if server and teleportFails >= C.FAILS_BEFORE_RANDOM then
			-- Varios teleports seguidos fallaron: devuelvo la reserva y pruebo uno aleatorio
			releaseServer(server.id)
			server = nil
			useRandom = true
			setHop("Varios errores de teleport: salto aleatorio", THEME.Warn)
		elseif server then
			pickFails = 0
			state.visited[server.id] = os.time()
			-- si el Worker ya lo reservó, al llegar no hace falta reservarlo otra vez
			state.pickedId = claimed and server.id or nil
			saveState()
		else
			pickFails += 1
			if pickFails >= C.PICK_FAILS_BEFORE_RANDOM or teleportFails >= C.FAILS_BEFORE_RANDOM then
				useRandom = true
				setHop("Sin lista (" .. tostring(err) .. "): salto aleatorio", THEME.Warn)
			else
				setHop(tostring(err) .. " • reintento en 3s", THEME.Warn)
				hopRetryAt = os.clock() + 3
				hopping = false
				return
			end
		end
	end

	ensureQueued() -- por si no se pudo al arrancar

	lastTeleportAt = os.clock()
	fastRetry = false
	currentTarget = server and server.id or nil
	hopStage = "teleport"
	saveState(true) -- vacío el estado a disco antes de salir (si no, se perdería al cambiar de servidor)

	local ok, perr
	if useRandom then
		pickFails = 0
		teleportFails = 0
		setHop("Saltando a un servidor aleatorio...", THEME.Green)
		ok, perr = pcall(function()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)
	else
		setHop(string.format("Saltando (%d/%d jugadores)...", server.playing or 0, server.maxPlayers or 0), THEME.Green)
		ok, perr = pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
		end)
	end

	if not ok then
		warn("[EggHunter] el teleport no pudo iniciar:", perr)
		if server then H.markBad(server.id) end
		teleportFails += 1
		fastRetry = true
		setHop("Falló el teleport, probando otro servidor...", THEME.Warn)
		hopRetryAt = os.clock() + 2
		hopping = false
		return
	end

	task.delay(C.TELEPORT_WAIT, function()
		if UI.alive() and hopping and hopToken == myToken then
			hopping = false
			-- 45 s y no entró: ese servidor no responde. Se marca malo y se deja reservado para que otros bots lo eviten
			if currentTarget then H.markBad(currentTarget) end
			hopRetryAt = os.clock() + C.HOP_RETRY_SECONDS
		end
	end)
end

local function hopServer()
	if hopping then return end
	if C.HOP_MODE ~= "random" and not httpRequest then
		setHop("Tu ejecutor no tiene request()", THEME.Warn)
		return
	end

	local gap = C.MIN_TELEPORT_GAP - (os.clock() - lastTeleportAt)
	if gap > 0 then
		hopRetryAt = os.clock() + gap
		return
	end

	hopping = true
	hopToken += 1
	hopStage = "pick"
	hopStartedAt = os.clock()
	local myToken = hopToken

	task.spawn(function()
		local okRun, err = pcall(doHop, myToken)
		if not okRun then
			warn("[EggHunter] error al saltar:", err)
			if hopToken == myToken and hopStage == "pick" then
				hopping = false
				hopRetryAt = os.clock() + 3
			end
		end
	end)
end

local lastInitFailAt = 0

-- Cierra el cartel de error de teleport para que no tape la pantalla (mejor esfuerzo, depende del ejecutor)
local function dismissErrorPrompt()
	pcall(function() GuiService:ClearError() end)
	pcall(function()
		if not okCoreGui or not CoreGui then return end
		local gui = CoreGui:FindFirstChild("RobloxPromptGui")
		local overlay = gui and gui:FindFirstChild("promptOverlay")
		local prompt = overlay and overlay:FindFirstChild("ErrorPrompt")
		if prompt and prompt:IsA("GuiObject") then prompt.Visible = false end
	end)
end

local SOFT_FAILS = {
	[Enum.TeleportResult.GameFull] = true,
	[Enum.TeleportResult.GameEnded] = true,
	[Enum.TeleportResult.GameNotFound] = true,
	[Enum.TeleportResult.Unauthorized] = true,
}

table.insert(connections, TeleportService.TeleportInitFailed:Connect(function(player, result, message)
	if player ~= LocalPlayer then return end
	local resultName = result and result.Name or "?"
	warn("[EggHunter] TeleportInitFailed:", resultName, message)
	lastInitFailAt = os.clock()
	if C.AUTO_DISMISS_ERRORS then task.delay(0.4, dismissErrorPrompt) end

	if result == Enum.TeleportResult.IsTeleporting then
		setHop("Ya hay un teleport en curso, espero...", THEME.Warn)
		return
	end

	if currentTarget then
		if result == Enum.TeleportResult.Flooded then
			releaseServer(currentTarget) -- el servidor no tiene la culpa: fui yo saltando muy rápido
		else
			H.markBad(currentTarget)     -- sin soltar la reserva: los demás bots también lo evitan un rato
		end
	end

	local wait
	if result == Enum.TeleportResult.Flooded then
		wait = 20
	elseif SOFT_FAILS[result] then
		wait = 1
		fastRetry = true
	else
		teleportFails += 1
		fastRetry = true
		wait = math.min(1 + 2 * teleportFails, 15)
	end

	setHop(string.format("Teleport falló (%s), reintento en %ds", resultName, wait), THEME.Warn)
	hopRetryAt = os.clock() + wait
	hopping = false
end))

-- Respaldo: a veces el error (768-775, p. ej. 769) llega solo como cartel, sin TeleportInitFailed
table.insert(connections, GuiService.ErrorMessageChanged:Connect(function()
	local okC, code = pcall(function() return GuiService:GetErrorCode().Value end)
	if not okC or code < 768 or code > 775 then return end
	warn("[EggHunter] Error de teleport en pantalla:", code)
	if C.AUTO_DISMISS_ERRORS then task.delay(0.4, dismissErrorPrompt) end

	-- Si TeleportInitFailed ya lo manejó, no cuento el fallo dos veces
	if os.clock() - lastInitFailAt < 3 then return end
	-- Si no estaba saltando yo, no es asunto mío
	if not hopping and os.clock() - lastTeleportAt > C.TELEPORT_WAIT then return end

	if currentTarget then H.markBad(currentTarget) end
	teleportFails += 1
	fastRetry = true
	local wait = math.min(1 + 2 * teleportFails, 15)
	setHop(string.format("Error de teleport (%d), reintento en %ds", code, wait), THEME.Warn)
	hopRetryAt = os.clock() + wait
	hopping = false
end))

--==================================================
-- AUTO-RECONEXIÓN (desconexión / kick, NO errores de teleport)
--==================================================
local function logDisconnect(source, code, msg)
	local line = string.format("%s | %s | code=%s | %s | job=%s | modo=%s | destino=%s",
		os.date("%Y-%m-%d %H:%M:%S"), tostring(source), tostring(code), tostring(msg),
		tostring(game.JobId), tostring(botMode), tostring(currentTarget))
	warn("[EggHunter] Desconexión detectada: " .. line)
	if canFile and C.DISCONNECT_LOG ~= "" then
		pcall(function()
			local old = isfile(C.DISCONNECT_LOG) and readfile(C.DISCONNECT_LOG) or ""
			if #old > 20000 then old = old:sub(-10000) end
			writefile(C.DISCONNECT_LOG, old .. line .. "\n")
		end)
	end
end

-- Pulsa el botón "Reintentar / Reconectar" del cartel de error (mejor esfuerzo). Devuelve true si lo pulsó.
local RETRY_WORDS = { "reintent", "reconect", "retry", "reconnect" }
local function pressRetryButton()
	local pressed = false
	pcall(function()
		if not okCoreGui or not CoreGui then return end
		local gui = CoreGui:FindFirstChild("RobloxPromptGui")
		local overlay = gui and gui:FindFirstChild("promptOverlay")
		if not overlay then return end
		for _, d in ipairs(overlay:GetDescendants()) do
			if d:IsA("GuiButton") then
				local text = ""
				if d:IsA("TextButton") then text = d.Text end
				if text == "" then
					for _, t in ipairs(d:GetDescendants()) do
						if t:IsA("TextLabel") and t.Text ~= "" then text = t.Text break end
					end
				end
				text = string.lower(text)
				for _, w in ipairs(RETRY_WORDS) do
					if text:find(w, 1, true) then
						if type(firesignal) == "function" then
							pcall(firesignal, d.MouseButton1Click)
							pcall(firesignal, d.Activated)
							pressed = true
						elseif type(getconnections) == "function" then
							for _, c in ipairs(getconnections(d.Activated)) do pcall(function() c:Fire() end) end
							for _, c in ipairs(getconnections(d.MouseButton1Click)) do pcall(function() c:Fire() end) end
							pressed = true
						end
						return
					end
				end
			end
		end
	end)
	return pressed
end

local rejoining = false
-- (v4.7) "No hay respuesta del servidor": el servidor al que iba no existe o está muerto.
-- "Reintentar" volvería al MISMO servidor, así que con estos códigos no se pulsa.
H.CONNECT_FAIL = { [277] = true, [279] = true }

local function startRejoin(source, code, msg)
	if rejoining then return end
	logDisconnect(source, code, msg)
	if not state.autoHop then return end
	rejoining = true
	local errorAt = os.clock()
	local connectFail = H.CONNECT_FAIL[code] == true

	-- El teleport que estaba en vuelo ya terminó mal: lo doy por muerto (si no, esperaría los 45 s del temporizador)
	if hopping and hopStage == "teleport" then
		hopToken += 1
		hopping = false
	end
	-- Error justo después de mi propio salto = el servidor al que iba está muerto o vacío: que nadie lo vuelva a elegir.
	-- (la reserva en el Worker NO se suelta: así los demás bots también lo evitan)
	if connectFail and currentTarget and os.clock() - lastTeleportAt < 120 then
		H.markBad(currentTarget)
		__log("Error " .. tostring(code) .. ": el servidor " .. tostring(currentTarget) .. " no respondió, queda marcado como malo")
		currentTarget = nil
	end
	setHop(string.format("Error %s: busco otro servidor...", tostring(code)), THEME.Warn)
	pcall(saveState, true)

	task.spawn(function()
		for attempt = 1, 40 do
			task.wait(attempt == 1 and 3 or math.min(4 + attempt * 2, 25))
			if _G.EggHunterInstance ~= INSTANCE_ID then break end
			-- Si el servidor volvió a contestar escaneos, fue falsa alarma: dejo de reintentar
			if lastScan.at > errorAt then break end
			ensureQueued()

			-- Un intento mío sigue en curso (buscando servidor o teleport recién mandado): no lo piso
			local busy = hopping and os.clock() - math.max(hopStartedAt, lastTeleportAt) < C.TELEPORT_WAIT + 2
			if not busy then
				if hopping then hopToken += 1; hopping = false end -- se atascó: lo reinicio

				-- "Reintentar": solo como último recurso y nunca con 279/277
				local pressed = (not connectFail) and attempt % 4 == 0 and pressRetryButton()
				if not pressed then
					if httpRequest and attempt % 3 ~= 0 then
						-- servidor NUEVO y con gente, elegido por el mismo sistema de saltos (lista fresca + reserva)
						hopRetryAt, lastTeleportAt = 0, 0
						hopServer()
					else
						-- que Roblox elija uno solo (no depende de mi lista)
						lastTeleportAt = os.clock()
						pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
					end
				end
			end
		end
		rejoining = false
	end)
end

local function currentErrorInfo()
	local okC, code = pcall(function() return GuiService:GetErrorCode().Value end)
	local okM, msg = pcall(function() return GuiService:GetErrorMessage() end)
	return okC and code or 0, okM and msg or ""
end

if C.AUTO_REJOIN then
	-- (a) Cartel de error de Roblox (necesita CoreGui)
	if okCoreGui and CoreGui then
		task.spawn(function()
			pcall(function()
				local gui = CoreGui:WaitForChild("RobloxPromptGui", 60)
				local overlay = gui and gui:WaitForChild("promptOverlay", 60)
				if not overlay then return end

				local function check(child)
					if child.Name ~= "ErrorPrompt" then return end
					task.wait(2)
					local code, msg = currentErrorInfo()
					if code == 0 then return end
					if code >= 768 and code <= 775 then return end -- errores de teleport: ya los maneja el salto
					startRejoin("cartel", code, msg)
				end

				table.insert(connections, overlay.ChildAdded:Connect(function(child)
					task.spawn(check, child)
				end))
				local existing = overlay:FindFirstChild("ErrorPrompt")
				if existing then task.spawn(check, existing) end
			end)
		end)
	end

	-- (b) Respaldo sin CoreGui: GuiService avisa del error aunque no podamos ver el cartel
	table.insert(connections, GuiService.ErrorMessageChanged:Connect(function()
		task.delay(2, function()
			local code, msg = currentErrorInfo()
			if code == 0 or (code >= 768 and code <= 775) then return end
			startRejoin("guiservice", code, msg)
		end)
	end))

	-- (c) Caída de red / conexión cerrada por el servidor
	if C.REJOIN_ON_NETWORK_LOSS then
		local okNC, NetworkClient = pcall(game.GetService, game, "NetworkClient")
		if okNC and NetworkClient then
			table.insert(connections, NetworkClient.ChildRemoved:Connect(function()
				task.delay(5, function()
					-- Si fue por un teleport mío no es una desconexión
					if hopping or os.clock() - lastTeleportAt < C.TELEPORT_WAIT then return end
					local code, msg = currentErrorInfo()
					startRejoin("red", code, msg)
				end)
			end))
		end
	end
end

--==================================================
-- AYUDAS DE LA CACERÍA
--==================================================
local function hasRareHere()
	for _, e in ipairs(eggs) do
		if C.NOTIFY_RARITIES[e.rarity.name] and e.moneyRaw >= C.RARE_MIN_VALUE and areaAllowed(e) and isNotifiable(e) then
			return true
		end
	end
	return false
end

local function hasPendingNotify()
	if not radarOn or not C.RELAY_CONFIGURED or not httpRequest then return false end
	if os.clock() < radarBlockedUntil then return false end
	if cycleBlocksNotify() then return false end
	for _, e in ipairs(eggs) do
		if isAutoNotifyCandidate(e) then return true end
	end
	return false
end

-- ¿Se están llenando todavía los huevos?
local function fillStatus()
	if C.EXPECTED_EGGS <= 0 or not scannedOnce then return false end
	local n = #eggs
	local phase = cyclePhase()
	if phase ~= nil and phase < C.FILL_STABLE_SECONDS then return true, n end
	if n >= math.ceil(C.EXPECTED_EGGS * C.FILL_RATIO) then return false end
	if phase then
		-- Después de la renovación espera más tiempo
		return phase < C.FILL_WAIT_MAX, n
	end
	if lastGrowAt > 0 and os.clock() - lastGrowAt < C.FILL_STABLE_SECONDS then return true, n end
	return false
end

-- ¿Ya se vio un raro en el ciclo actual? (se guarda en el archivo, así sobrevive a los saltos)
local function rareThisCycle(phase)
	if not phase or type(state.rareCycleStart) ~= "number" then return false end
	return math.abs(state.rareCycleStart - math.floor(serverClock() - phase + 0.5)) <= 2
end

--==================================================
-- BUCLE DE CAZA
--==================================================
local huntStartedAt = os.clock()
local hopAt, hopCap

-- Un "tick" de la cacería (cada segundo). Corre dentro de pcall: un error ya no mata el bucle.
local function huntTick()
	-- Vigilante: si buscar servidor se quedó pegado, reinicio el salto
	if hopping and hopStage == "pick" and os.clock() - hopStartedAt > C.HOP_STUCK_SECONDS then
		hopToken += 1
		hopping = false
		hopRetryAt = os.clock() + 2
		warn("[EggHunter] el salto se atascó buscando servidor: lo reinicio")
	end

	-- (v4.7) reconectando tras un error: el bucle de reconexión es el único que manda teleports
	if rejoining then
		botMode, restMode = "hopping", false
		hopAt, hopCap = nil, nil
		return
	end

	if not state.autoHop then
		botMode, restMode = "idle", false
		hopAt, hopCap = nil, nil
		return
	end
	if hopping or os.clock() < hopRetryAt then
		botMode, restMode = "hopping", false
		hopAt, hopCap = nil, nil
		return
	end
	botMode, restMode = "hunting", false

	-- Red de seguridad: nunca se queda más de MAX_STAY_SECONDS en el mismo servidor, pase lo que pase
	if os.clock() - huntStartedAt > C.MAX_STAY_SECONDS then
		hopAt, hopCap = nil, nil
		setHop("Mucho rato en este servidor • saltando", THEME.Warn)
		hopServer()
		return
	end

	local ready = scannedOnce or (os.clock() - huntStartedAt) > C.SCAN_TIMEOUT
	local phase = cyclePhase()
	-- Ventana larga si ya salió un raro este ciclo; corta si no ha salido nada
	local foundCycle = rareThisCycle(phase)
	local windowLen = foundCycle and C.SEARCH_WINDOW or C.QUICK_WINDOW
	local stale = phase ~= nil and phase >= windowLen
	-- Sin soporte de archivos la calibración no se puede guardar: mejor no quedarse esperando
	local calibrating = C.CYCLE_MODE == "auto" and state.cycleOffset == nil and canFile
		and (os.clock() - huntStartedAt) < math.min(C.CALIBRATION_TIMEOUT, C.CALIBRATION_MAX_STAY)
	local now = os.time()

	-- Vigilante: servidor sin respuesta (no escanea nada bien en mucho rato) = salto
	local knowsGame = snapshotRemote ~= nil or state.placeId == game.PlaceId or C.PLACE_ID == game.PlaceId
	if knowsGame and os.clock() - math.max(lastScan.at, huntStartedAt) > C.STUCK_HOP_SECONDS then
		hopAt, hopCap = nil, nil
		setHop("Servidor sin respuesta • saltando", THEME.Warn)
		print("[EggHunter] Salto: sin escaneos buenos en " .. C.STUCK_HOP_SECONDS .. "s")
		hopServer()
		return
	end

	if scanRevision ~= confirmedScanRevision then
		confirmedScanRevision = scanRevision
		local fresh = scannedOnce and (os.clock() - lastScan.at) < 25
		if fresh and hasRareHere() then
			rareConfirmCount += 1
			dryCount = 0
		else
			rareConfirmCount = 0
			if fresh then
				-- Solo cuenta como "sin raro" si el servidor ya cargó los huevos (o si ya pasó el tiempo de gracia)
				local loaded = #eggs >= C.DRY_MIN_EGGS or (os.clock() - ARRIVED_AT) >= C.DRY_LOAD_GRACE
				if loaded then dryCount += 1 end
			end
		end
	end
	local rareConfirmed = rareConfirmCount >= 2 and scannedOnce
		and (os.clock() - lastScan.at) < 25 and hasRareHere()
	local dryConfirmed = C.HOP_WHEN_DRY and not rareConfirmed
		and dryCount >= C.DRY_SCANS_NEEDED and scannedOnce

	-- Salió un raro: este ciclo se busca con la ventana larga (aunque ya estuviera descansando)
	if rareConfirmed and phase and not foundCycle then
		state.rareCycleStart = math.floor(serverClock() - phase + 0.5)
		saveState()
		foundCycle = true
		windowLen = C.SEARCH_WINDOW
		stale = phase >= windowLen
	end

	if rareConfirmed then
		state.huntLastRare = now
		if not state.huntActive and not stale then
			state.huntActive = true
			saveState()
			print("[EggHunter] Raro CONFIRMADO → cacería activa")
		end
	end

	if state.huntActive then
		local endReason
		if stale then
			endReason = "terminó la ventana de búsqueda"
		elseif now - (state.huntLastRare or 0) > C.HUNT_IDLE_SECONDS then
			endReason = "sin ver raros en " .. C.HUNT_IDLE_SECONDS .. "s"
		end
		if endReason then
			state.huntActive = false
			rareConfirmCount = 0
			hopAt, hopCap = nil, nil
			saveState()
			print("[EggHunter] Cacería terminada: " .. endReason)
		end
	end

	if not ready then
		hopAt, hopCap = nil, nil
		setHop("Escaneando este servidor...", THEME.Cyan)

	elseif calibrating then
		hopAt, hopCap = nil, nil
		botMode = "calibrating"
		setHop(string.format("Calibrando ciclo: %d/3 renovaciones vistas", math.min(#cycleSamples, 3)), THEME.Cyan)

	elseif stale then
		hopAt, hopCap = nil, nil
		dryCount = 0
		botMode = "resting"
		local remain = math.max(0, math.ceil(C.CYCLE_SECONDS - phase))
		-- Descanso ligero: escanea lento hasta poco antes de la renovación
		restMode = remain > C.REST_WAKE_BEFORE
		-- Justo antes de despertar pide la lista (el Worker la reparte desde su caché compartida)
		if remain <= C.REST_PREFETCH_BEFORE then prefetchList() end
		-- El contador solo cambia cada REST_UI_STEP segundos: menos trabajo para la UI
		local shown = math.ceil(remain / C.REST_UI_STEP) * C.REST_UI_STEP
		setHop(string.format(foundCycle and "Descansando: nuevos huevos en %ds"
			or "Sin raros este ciclo: espero el reinicio en %ds", shown), THEME.Gold)

	elseif rareConfirmed or dryConfirmed then
		local filling, fillN = fillStatus()

		if filling then
			hopAt = nil
			dryCount = 0
			setHop(string.format("Esperando huevos nuevos: %d/%d", fillN or 0, C.EXPECTED_EGGS), THEME.Cyan)
		elseif rareConfirmed and C.HOLD_IF_ALONE and #Players:GetPlayers() <= 1 then
			hopAt, hopCap = nil, nil
			botMode = "holding"
			setHop("¡Raro aquí! Estoy solo: me quedo para que el link siga vivo", THEME.Gold)
		else
			if not hopAt then
				local base = fastRetry and 1 or (rareConfirmed and C.HOP_DELAY_SECONDS or C.DRY_HOP_DELAY)
				local jitter = math.random() * (C.HOP_JITTER or 0)
				hopAt = os.clock() + base + jitter
				hopCap = hopAt + C.NOTIFY_HOP_GRACE
			end
			if rareConfirmed and (sending or isLoading or hasPendingNotify()) then
				hopAt = math.min(math.max(hopAt, os.clock() + 2), hopCap)
			end

			local left = math.ceil(hopAt - os.clock())
			if left > 0 and left <= 4 then prefetchList() end

			if left > 0 then
				local windowLeft = phase and math.max(0, math.ceil(windowLen - phase)) or nil
				setHop(
					string.format(rareConfirmed and "¡Raro aquí! Saltando en %ds%s" or "Sin raro aquí • saltando en %ds%s",
						left, windowLeft and (" • ventana: " .. windowLeft .. "s") or ""),
					rareConfirmed and THEME.Gold or THEME.Cyan
				)
			else
				hopAt, hopCap = nil, nil
				dryCount = 0
				print(rareConfirmed and "[EggHunter] Salto: raro confirmado en esta sala"
					or "[EggHunter] Salto: sala sin raros, sigo buscando")
				hopServer()
			end
		end

	else
		hopAt, hopCap = nil, nil
		if C.HOP_WHEN_DRY then
			setHop(string.format("Revisando este servidor (%d/%d)...", math.min(dryCount, C.DRY_SCANS_NEEDED), C.DRY_SCANS_NEEDED), THEME.Muted)
		elseif phase then
			setHop(string.format("Sin raro aquí • no salta • reinicio en %ds", math.ceil(C.CYCLE_SECONDS - phase)), THEME.Muted)
		else
			setHop("Sin raro aquí • esperando (no salta)", THEME.Muted)
		end
	end
end

task.spawn(function()
	local lastErrAt, errCount = 0, 0
	while UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
		task.wait(1)
		local ok, err = pcall(huntTick)
		if not ok then
			errCount += 1
			-- no inundo la consola si el mismo error se repite cada segundo
			if os.clock() - lastErrAt > 10 then
				lastErrAt = os.clock()
				warn("[EggHunter] error en la cacería (sigo funcionando):", err, "(x" .. errCount .. ")")
			end
		end
	end
end)

--==================================================
-- EVENTOS Y ARRANQUE
--==================================================
UI.onRefresh = function() loadEggs(true) end
UI.onHopNow = function()
	hopRetryAt = 0
	hopServer()
end
UI.onAuto = function()
	autoRefresh = not autoRefresh
	UI.setAuto(autoRefresh)
end
UI.onAutoHop = function()
	state.autoHop = not state.autoHop
	saveState()
	applyHopState()
	if state.autoHop then
		setHop(C.HOP_WHEN_DRY and "Salto automático activado: busca servidores con raros"
			or "Salto automático activado: solo salta si hay raro aquí", THEME.Green)
	end
end

task.spawn(function()
	while UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
		local wait = scanDelay
		-- Descansando: no hay nada que buscar hasta la renovación, se escanea más espaciado
		if restMode and failStreak == 0 and wait < C.REST_SCAN_SECONDS then wait = C.REST_SCAN_SECONDS end
		task.wait(wait)
		if autoRefresh then
			local ok, err = pcall(loadEggs)
			if not ok then warn("[EggHunter] error al lanzar el escaneo:", err) end
		end
	end
end)

--==================================================
-- LATIDO AL WORKER (panel de bots y alertas del administrador)
--==================================================
local heartbeatOn = C.HEARTBEAT and C.RELAY_CONFIGURED and httpRequest ~= nil
local warnedHeartbeat403 = false

-- Devuelve: ok, código, segundos hasta el próximo latido (según el Worker)
local function sendHeartbeat()
	local res = safeRequest({
		Url = C.RELAY_URL .. "/api/bot/heartbeat",
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode({
			key = C.RELAY_KEY,
			botId = BOT_ID,
			name = LocalPlayer.Name,
			jobId = game.JobId,
			placeId = tostring(game.PlaceId),
			players = #Players:GetPlayers(),
			maxPlayers = Players.MaxPlayers,
			mode = botMode,
			label = lastHopText or "",
			autoHop = state.autoHop == true,
			eggs = #eggs,
			version = C.VERSION,
		}),
	}, 10)
	if not res then return false, 0 end
	local code = res.StatusCode or 0
	if code ~= 200 then return false, code end
	local okJ, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
	return true, code, okJ and type(data) == "table" and tonumber(data.next) or nil
end

if heartbeatOn then
	task.spawn(function()
		task.wait(4) -- que el primer latido ya lleve el estado real de este servidor
		local fails = 0
		while UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
			local okRun, ok, code, nextSec = pcall(sendHeartbeat)
			local delay = C.HEARTBEAT_SECONDS

			if okRun and ok then
				fails = 0
				if nextSec then delay = math.clamp(nextSec, 30, 180) end
			elseif okRun and (code == 404 or code == 405) then
				print("[EggHunter] Worker sin /api/bot/heartbeat → latido desactivado")
				break
			elseif okRun and code == 403 then
				if not warnedHeartbeat403 then
					warnedHeartbeat403 = true
					warn("[EggHunter] Latido rechazado (403): revisa que la clave esté en ALLOWED_KEYS del Worker")
				end
				delay = 300
			else
				fails += 1
				delay = math.min(15 * fails, 120)
			end

			-- Descansando no hace falta avisar tan seguido
			if botMode == "resting" and delay < C.HEARTBEAT_REST_SECONDS then delay = C.HEARTBEAT_REST_SECONDS end
			task.wait(delay)
		end
	end)
end

UI.Gui.Destroying:Connect(function()
	if _G.EggHunterInstance == INSTANCE_ID then
		__log("La ventana se cerró o fue destruida: el script se detiene")
	end
	for _, c in ipairs(connections) do c:Disconnect() end
	-- Solo devuelvo el render 3D si no hay otra instancia nueva tomando el control
	if _G.EggHunterInstance == INSTANCE_ID then restoreRender() end
end)

UI.setAuto(autoRefresh)
applyHopState()
UI.setSort(sortIndex)
applyLowPower()

if state.autoHop then
	setHop(C.HOP_WHEN_DRY and "Salto automático activado: busca servidores con raros"
		or "Salto automático activado: solo salta si hay raro aquí", THEME.Green)
end

task.delay(0.8, loadEggs)
-- Pide la lista de servidores apenas llego (si ya hay una fresca en caché no hace nada),
-- así el primer salto no tiene que esperar a Roblox.
if state.autoHop then task.delay(1.5, prefetchList) end

__log(string.format("v%s LISTO • autoHop=%s • bajo consumo=%s • lista vía Worker=%s • latido=%s • placeId=%s",
	C.VERSION, tostring(state.autoHop), tostring(C.LOW_POWER_MODE),
	tostring(C.WORKER_SERVERS and C.RELAY_CONFIGURED), tostring(heartbeatOn), tostring(game.PlaceId)))

end

-- Si el arranque falla (red, GitHub, diseño...) se reintenta; antes el bot se quedaba muerto en ese servidor
local function __run(try)
	local ok, res = xpcall(__main, function(e) return debug.traceback(tostring(e), 2) end)
	if ok and res ~= "retry" then return end
	if not ok then __log("ERROR FATAL: el script se cayó:\n" .. tostring(res)) end
	_G.EggHunterBootAt = nil
	if try >= 40 then
		__log("Sin éxito tras " .. try .. " intentos de arranque: me rindo")
		return
	end
	local wait = math.min(10 * try, 60)
	__log("Reintento de arranque " .. (try + 1) .. " en " .. wait .. "s")
	task.delay(wait, function()
		if _G.EggHunterInstance ~= nil then return end
		__run(try + 1)
	end)
end
__run(1)
