# Script para crear el mapa completo de Hollow Knight

$baseUrl = "http://localhost:8080/api"

Write-Host "CREANDO MAPA COMPLETO DE HOLLOW KNIGHT" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Funcion para hacer requests
function Invoke-ApiRequest {
    param($Method, $Uri, $Body = $null)
    try {
        if ($Body) {
            $response = Invoke-RestMethod -Uri $Uri -Method $Method -Body ($Body | ConvertTo-Json) -ContentType "application/json"
        } else {
            $response = Invoke-RestMethod -Uri $Uri -Method $Method
        }
        return $response
    } catch {
        Write-Host "Error en $Uri : $_" -ForegroundColor Red
        return $null
    }
}

# 1. LIMPIAR BASE DE DATOS
Write-Host "Limpiando base de datos..." -ForegroundColor Yellow
Invoke-ApiRequest -Method Delete -Uri "$baseUrl/rooms/clear"
Write-Host "Base de datos limpia" -ForegroundColor Green
Write-Host ""

# 2. CREAR AREAS
Write-Host "Creando areas de Hollow Knight..." -ForegroundColor Yellow

$rooms = @(
    @{ name = "Dirtmouth"; area = "Dirtmouth"; isFastTravel = $true }
    @{ name = "King's Pass"; area = "King's Pass"; isFastTravel = $false }
    @{ name = "Forgotten Crossroads"; area = "Crossroads"; isFastTravel = $false }
    @{ name = "Greenpath"; area = "Greenpath"; isFastTravel = $false }
    @{ name = "Fog Canyon"; area = "Fog Canyon"; isFastTravel = $false }
    @{ name = "Queen's Gardens"; area = "Queen's Gardens"; isFastTravel = $true }
    @{ name = "Fungal Wastes"; area = "Fungal Wastes"; isFastTravel = $false }
    @{ name = "City of Tears"; area = "City of Tears"; isFastTravel = $true }
    @{ name = "Royal Waterways"; area = "Royal Waterways"; isFastTravel = $false }
    @{ name = "Ancient Basin"; area = "Ancient Basin"; isFastTravel = $false }
    @{ name = "The Abyss"; area = "The Abyss"; isFastTravel = $false }
    @{ name = "Crystal Peak"; area = "Crystal Peak"; isFastTravel = $false }
    @{ name = "Resting Grounds"; area = "Resting Grounds"; isFastTravel = $true }
    @{ name = "Kingdom's Edge"; area = "Kingdom's Edge"; isFastTravel = $false }
    @{ name = "Deepnest"; area = "Deepnest"; isFastTravel = $false }
    @{ name = "The Hive"; area = "The Hive"; isFastTravel = $false }
    @{ name = "Howling Cliffs"; area = "Howling Cliffs"; isFastTravel = $false }
    @{ name = "Colosseum of Fools"; area = "Kingdom's Edge"; isFastTravel = $false }
)

$roomIds = @()

foreach ($room in $rooms) {
    $response = Invoke-ApiRequest -Method Post -Uri "$baseUrl/rooms" -Body $room
    if ($response) {
        $roomIds += $response.id
        $icon = if ($room.isFastTravel) { "[FastTravel]" } else { "" }
        Write-Host "  Creada: $($room.name) $icon" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "$($roomIds.Count) areas creadas exitosamente" -ForegroundColor Green
Write-Host ""

# Esperar un poco
Start-Sleep -Seconds 2

# 3. OBTENER IDs ACTUALES
Write-Host "Obteniendo IDs de las salas..." -ForegroundColor Yellow
$allRooms = Invoke-ApiRequest -Method Get -Uri "$baseUrl/rooms"

# Crear un mapa nombre -> id
$roomMap = @{}
foreach ($room in $allRooms) {
    $roomMap[$room.name] = $room.id
}

Write-Host "IDs obtenidos correctamente" -ForegroundColor Green
Write-Host ""

# 4. CREAR CONEXIONES
Write-Host "Creando conexiones entre areas..." -ForegroundColor Yellow

$connections = @(
    @("Dirtmouth", "King's Pass")
    @("King's Pass", "Forgotten Crossroads")
    @("Forgotten Crossroads", "Greenpath")
    @("Forgotten Crossroads", "Fog Canyon")
    @("Forgotten Crossroads", "Fungal Wastes")
    @("Forgotten Crossroads", "Crystal Peak")
    @("Forgotten Crossroads", "Resting Grounds")
    @("Forgotten Crossroads", "City of Tears")
    @("Greenpath", "Fog Canyon")
    @("Greenpath", "Queen's Gardens")
    @("Fog Canyon", "Queen's Gardens")
    @("Fungal Wastes", "Deepnest")
    @("Fungal Wastes", "Queen's Gardens")
    @("City of Tears", "Royal Waterways")
    @("City of Tears", "Crystal Peak")
    @("City of Tears", "Kingdom's Edge")
    @("Royal Waterways", "Ancient Basin")
    @("Ancient Basin", "The Abyss")
    @("Ancient Basin", "Kingdom's Edge")
    @("Crystal Peak", "Resting Grounds")
    @("Crystal Peak", "Howling Cliffs")
    @("Resting Grounds", "City of Tears")
    @("Kingdom's Edge", "Colosseum of Fools")
    @("Deepnest", "The Hive")
    @("Deepnest", "Ancient Basin")
    @("Deepnest", "Kingdom's Edge")
    @("Dirtmouth", "Howling Cliffs")
)

$connectionCount = 0
foreach ($connection in $connections) {
    $room1Name = $connection[0]
    $room2Name = $connection[1]
    
    if ($roomMap.ContainsKey($room1Name) -and $roomMap.ContainsKey($room2Name)) {
        $room1Id = $roomMap[$room1Name]
        $room2Id = $roomMap[$room2Name]
        
        $connectionBody = @{
            room1Id = $room1Id
            room2Id = $room2Id
        }
        
        $response = Invoke-ApiRequest -Method Post -Uri "$baseUrl/rooms/connections" -Body $connectionBody
        if ($response) {
            $connectionCount++
            Write-Host "  Conectadas: $room1Name <-> $room2Name" -ForegroundColor Green
        }
    }
}

Write-Host ""
Write-Host "$connectionCount conexiones creadas" -ForegroundColor Green
Write-Host ""

# 5. AUTO-CONECTAR VIAJES RAPIDOS
Write-Host "Auto-conectando estaciones de viaje rapido..." -ForegroundColor Yellow
Invoke-ApiRequest -Method Post -Uri "$baseUrl/rooms/fast-travel/connect-all"
Write-Host "Estaciones de viaje rapido conectadas automaticamente" -ForegroundColor Green
Write-Host ""

# 6. ESTADISTICAS FINALES
Write-Host "ESTADISTICAS DEL MAPA" -ForegroundColor Cyan
Write-Host "=====================" -ForegroundColor Cyan

$totalRooms = Invoke-ApiRequest -Method Get -Uri "$baseUrl/rooms/count"
$totalConnections = Invoke-ApiRequest -Method Get -Uri "$baseUrl/rooms/connections/count"
$fastTravelRooms = Invoke-ApiRequest -Method Get -Uri "$baseUrl/rooms/fast-travel"

Write-Host "Total de areas: $totalRooms" -ForegroundColor White
Write-Host "Total de conexiones: $totalConnections" -ForegroundColor White
Write-Host "Estaciones de viaje rapido: $($fastTravelRooms.Count)" -ForegroundColor White
Write-Host ""

Write-Host "MAPA DE HOLLOW KNIGHT CREADO EXITOSAMENTE!" -ForegroundColor Green
Write-Host ""
Write-Host "Areas con viaje rapido:" -ForegroundColor Yellow
foreach ($ft in $fastTravelRooms) {
    Write-Host "  - $($ft.name)" -ForegroundColor Cyan
}
Write-Host ""
Write-Host "Ahora podes:" -ForegroundColor Yellow
Write-Host "  1. Ver el grafo en Neo4j Browser (http://localhost:7474)" -ForegroundColor White
Write-Host "  2. Ejecutar algoritmos con mas nodos y caminos" -ForegroundColor White
Write-Host "  3. Probar algoritmos entre diferentes areas" -ForegroundColor White
Write-Host ""
