# Script rapido para crear conexiones

$baseUrl = "http://localhost:8080/api"

# Obtener salas
$allRooms = Invoke-RestMethod -Uri "$baseUrl/rooms" -Method Get
$map = @{}
foreach ($r in $allRooms) { 
    $map[$r.name] = $r.id 
}

Write-Host "Creando 27 conexiones..." -ForegroundColor Yellow
Write-Host ""

# Funcion helper
function Connect-Rooms {
    param($name1, $name2)
    $id1 = $map[$name1]
    $id2 = $map[$name2]
    $body = @{ roomId1 = $id1; roomId2 = $id2 } | ConvertTo-Json
    try {
        Invoke-RestMethod -Uri "$baseUrl/rooms/connections" -Method Post -Body $body -ContentType "application/json" | Out-Null
        Write-Host "  OK: $name1 <-> $name2" -ForegroundColor Green
        return $true
    } catch {
        Write-Host "  ERROR: $name1 <-> $name2" -ForegroundColor Red
        return $false
    }
}

# Crear conexiones
$count = 0
$count += Connect-Rooms "Dirtmouth" "King's Pass"
$count += Connect-Rooms "King's Pass" "Forgotten Crossroads"
$count += Connect-Rooms "Forgotten Crossroads" "Greenpath"
$count += Connect-Rooms "Forgotten Crossroads" "Fog Canyon"
$count += Connect-Rooms "Forgotten Crossroads" "Fungal Wastes"
$count += Connect-Rooms "Forgotten Crossroads" "Crystal Peak"
$count += Connect-Rooms "Forgotten Crossroads" "Resting Grounds"
$count += Connect-Rooms "Forgotten Crossroads" "City of Tears"
$count += Connect-Rooms "Greenpath" "Fog Canyon"
$count += Connect-Rooms "Greenpath" "Queen's Gardens"
$count += Connect-Rooms "Fog Canyon" "Queen's Gardens"
$count += Connect-Rooms "Fungal Wastes" "Deepnest"
$count += Connect-Rooms "Fungal Wastes" "Queen's Gardens"
$count += Connect-Rooms "City of Tears" "Royal Waterways"
$count += Connect-Rooms "City of Tears" "Crystal Peak"
$count += Connect-Rooms "City of Tears" "Kingdom's Edge"
$count += Connect-Rooms "Royal Waterways" "Ancient Basin"
$count += Connect-Rooms "Ancient Basin" "The Abyss"
$count += Connect-Rooms "Ancient Basin" "Kingdom's Edge"
$count += Connect-Rooms "Crystal Peak" "Resting Grounds"
$count += Connect-Rooms "Crystal Peak" "Howling Cliffs"
$count += Connect-Rooms "Resting Grounds" "City of Tears"
$count += Connect-Rooms "Kingdom's Edge" "Colosseum of Fools"
$count += Connect-Rooms "Deepnest" "The Hive"
$count += Connect-Rooms "Deepnest" "Ancient Basin"
$count += Connect-Rooms "Deepnest" "Kingdom's Edge"
$count += Connect-Rooms "Dirtmouth" "Howling Cliffs"

Write-Host ""
Write-Host "TOTAL: $count conexiones creadas!" -ForegroundColor Cyan
Write-Host ""

# Estadisticas
$total = Invoke-RestMethod -Uri "$baseUrl/rooms/connections/count" -Method Get
Write-Host "Total de conexiones en la base: $total" -ForegroundColor White
