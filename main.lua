-- Ocultar la barra de estado
display.setStatusBar(display.HiddenStatusBar)

-- Variables globales y de estado
local puntuacion = 0
local mejorPuntuacion = 0 -- High Score
local velocidad = 3 
local direccionX = 1
local direccionY = 1
local tamanoCirculo = 80
local juegoActivo = true

-- Grupo de visualización para organizar elementos
local grupoJuego = display.newGroup()

-- --- 1. FONDO Y UI ---
local fondo = display.newRect(grupoJuego, display.contentCenterX, display.contentCenterY, display.contentWidth, display.contentHeight)
fondo:setFillColor(0.1, 0.1, 0.3) -- Azul oscuro profundo

local marcador = display.newText(grupoJuego, "Puntos: 0", display.contentCenterX, 60, native.systemFont, 30)
local textoHighScore = display.newText(grupoJuego, "Mejor: 0", display.contentCenterX, 100, native.systemFont, 20)

-- --- 2. EL OBJETIVO (CÍRCULO) ---
local circulo = display.newCircle(grupoJuego, display.contentCenterX, display.contentCenterY, tamanoCirculo / 2)
circulo:setFillColor(1, 0.2, 0.2)
circulo.strokeWidth = 3
circulo:setStrokeColor(1, 1, 1)

-- --- 3. FUNCIONES DE LÓGICA ---

-- Función de Game Over
local function finalizarJuego()
    juegoActivo = false
    Runtime:removeEventListener("enterFrame", moverCirculo)
    
    -- Actualizar High Score
    if puntuacion > mejorPuntuacion then
        mejorPuntuacion = puntuacion
        textoHighScore.text = "Mejor: " .. mejorPuntuacion
    end

    -- Pantalla de Game Over
    local rectOver = display.newRect(grupoJuego, display.contentCenterX, display.contentCenterY, display.contentWidth, display.contentHeight)
    rectOver:setFillColor(0, 0, 0, 0.8)
    
    local txtOver = display.newText(grupoJuego, "¡GAME OVER!", display.contentCenterX, display.contentCenterY - 50, native.systemFontBold, 40)
    local txtReiniciar = display.newText(grupoJuego, "Toca para reintentar", display.contentCenterX, display.contentCenterY + 50, native.systemFont, 25)
    
    -- Reiniciar el juego al tocar la pantalla de Game Over
    rectOver:addEventListener("tap", function()
        display.remove(grupoJuego) -- Limpia todo
        -- Aquí podrías llamar a una función que resetee las variables, 
        -- por ahora, la lógica simple es recargar el estado inicial.
        os.exit() -- Nota: En una app real usarías un gestor de escenas (Composer)
    end)
end

-- Movimiento del círculo
function moverCirculo(event)
    if not juegoActivo then return end

    circulo.x = circulo.x + (velocidad * direccionX)
    circulo.y = circulo.y + (velocidad * direccionY)

    -- Rebotar y lógica de "perder" si toca bordes (opcional) 
    if circulo.x >= display.contentWidth - (circulo.width/2) or circulo.x <= (circulo.width/2) then
        direccionX = -direccionX
    end

    if circulo.y >= display.contentHeight - (circulo.height/2) or circulo.y <= (circulo.height/2) then
        direccionY = -direccionY
    end
end

-- Función al tocar el círculo
local function tocarCirculo(event)
    if event.phase == "began" and juegoActivo then
        puntuacion = puntuacion + 1
        marcador.text = "Puntos: " .. puntuacion
        
        -- Reposicionar aleatoriamente
        circulo.x = math.random(circulo.width, display.contentWidth - circulo.width)
        circulo.y = math.random(circulo.height, display.contentHeight - circulo.height)

        -- 🔻 Reducción progresiva del tamaño (mínimo 20px)
        if circulo.path.radius > 10 then
            circulo.path.radius = circulo.path.radius - 1
        end

        -- Aumentar dificultad
        if puntuacion % 5 == 0 then
            velocidad = velocidad + 0.5
        end
        
        return true
    end
end

-- --- 4. ACTIVACIÓN ---
Runtime:addEventListener("enterFrame", moverCirculo)
circulo:addEventListener("touch", tocarCirculo)

-- Ejemplo de Game Over automático tras 10 segundos (para probar el sistema)
timer.performWithDelay(10000, finalizarJuego)