# Queries de Neo4j para Visualizar Algoritmos

Este documento contiene queries de Cypher para visualizar gráficamente el resultado de cada algoritmo implementado.

---

## 🎯 Queries Básicas

### Ver todo el grafo
```cypher
MATCH (r:Room)
OPTIONAL MATCH path = (r)-[:CONNECTS_TO]-(other:Room)
RETURN r, path
```

### Ver solo las salas
```cypher
MATCH (r:Room)
RETURN r
ORDER BY r.name
```

### Ver estadísticas del grafo
```cypher
MATCH (r:Room)
OPTIONAL MATCH (r)-[rel:CONNECTS_TO]-()
WITH r, COUNT(DISTINCT rel) as connections
RETURN 
  r.name as Sala,
  r.area as Area,
  r.isFastTravel as ViajeFast,
  connections/2 as NumConexiones
ORDER BY NumConexiones DESC
```

---

## 🔍 1. BFS (Breadth-First Search) - Exploración por Niveles

### Visualizar BFS desde Dirtmouth (nivel por nivel)
```cypher
MATCH path = (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*1..5]-(end:Room)
WITH start, end, path, length(path) as distance
ORDER BY distance
RETURN start, end, path, distance
LIMIT 50
```

### Ver todos los nodos alcanzables desde un punto (orden BFS)
```cypher
MATCH (start:Room {name: 'Dirtmouth'})
CALL apoc.path.expandConfig(start, {
    relationshipFilter: "CONNECTS_TO",
    bfs: true
})
YIELD path
RETURN path
LIMIT 30
```

### Alternativa simple - Ver niveles de distancia
```cypher
// Nivel 0: Inicio
MATCH (r:Room {name: 'Dirtmouth'})
RETURN r, 0 as nivel

UNION

// Nivel 1: Vecinos directos
MATCH (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*1]-(r:Room)
RETURN DISTINCT r, 1 as nivel

UNION

// Nivel 2: A 2 pasos
MATCH (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*2]-(r:Room)
WHERE NOT (start)-[:CONNECTS_TO]-(r)
RETURN DISTINCT r, 2 as nivel

UNION

// Nivel 3: A 3 pasos
MATCH (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*3]-(r:Room)
WHERE NOT (start)-[:CONNECTS_TO*1..2]-(r)
RETURN DISTINCT r, 3 as nivel
```

---

## 🌲 2. DFS (Depth-First Search) - Exploración en Profundidad

### Visualizar un camino DFS completo
```cypher
MATCH path = (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*]-(end:Room)
WITH path, length(path) as len
ORDER BY len DESC
LIMIT 1
RETURN path
```

### Ver todas las ramas desde un nodo
```cypher
MATCH path = (start:Room {name: 'Forgotten Crossroads'})-[:CONNECTS_TO*1..4]-(end:Room)
RETURN path
LIMIT 30
```

---

## 🛣️ 3. Dijkstra - Camino Más Corto

### Camino más corto entre dos puntos (algoritmo de Neo4j)
```cypher
MATCH (start:Room {name: 'Dirtmouth'}), (end:Room {name: 'The Abyss'})
MATCH path = shortestPath((start)-[:CONNECTS_TO*]-(end))
RETURN path, length(path) as distancia
```

### Todos los caminos más cortos (si hay empate)
```cypher
MATCH (start:Room {name: 'Dirtmouth'}), (end:Room {name: 'City of Tears'})
MATCH path = allShortestPaths((start)-[:CONNECTS_TO*]-(end))
RETURN path, length(path) as distancia
```

### Ver distancias desde un punto a todos los demás
```cypher
MATCH (start:Room {name: 'Dirtmouth'})
MATCH (end:Room)
WHERE start <> end
MATCH path = shortestPath((start)-[:CONNECTS_TO*]-(end))
RETURN 
  start.name as Origen,
  end.name as Destino,
  length(path) as Distancia
ORDER BY Distancia, Destino
```

### Visualizar múltiples caminos cortos
```cypher
MATCH (start:Room {name: 'Dirtmouth'})
MATCH path = shortestPath((start)-[:CONNECTS_TO*]-(end:Room))
WHERE end.name IN ['City of Tears', 'The Abyss', 'Queen\'s Gardens', 'Deepnest']
RETURN path, length(path) as distancia
ORDER BY distancia
```

---

## 🌳 4. Prim / Kruskal - Árbol de Expansión Mínima (MST)

### Simular un árbol de expansión mínima
```cypher
// Ver el grafo como árbol (sin ciclos redundantes)
MATCH (r:Room)
WITH r
MATCH path = shortestPath((r)-[:CONNECTS_TO*]-(other:Room))
WHERE id(r) < id(other)
RETURN path
LIMIT 17
```

### Ver conexiones mínimas para conectar todo
```cypher
MATCH (r:Room)
WITH collect(r) as rooms
UNWIND rooms as room1
UNWIND rooms as room2
WHERE id(room1) < id(room2)
MATCH path = shortestPath((room1)-[:CONNECTS_TO*]-(room2))
WITH path, length(path) as dist
ORDER BY dist
RETURN path
LIMIT 17
```

---

## 🎨 5. Greedy Coloring - Coloración de Grafos

### Ver nodos que NO están conectados (pueden tener el mismo color)
```cypher
MATCH (r1:Room), (r2:Room)
WHERE id(r1) < id(r2) 
  AND NOT (r1)-[:CONNECTS_TO]-(r2)
RETURN r1.name as Sala1, r2.name as Sala2
ORDER BY Sala1, Sala2
```

### Agrupar por área (simulación de colores)
```cypher
MATCH (r:Room)
RETURN r.area as Color, collect(r.name) as Salas
ORDER BY Color
```

### Ver el grafo completo para analizar coloración
```cypher
MATCH (r:Room)
OPTIONAL MATCH (r)-[rel:CONNECTS_TO]-(other:Room)
RETURN r, rel, other
```

---

## 🔢 6. Dynamic Programming - Todos los Caminos

### Contar cuántos caminos hay entre dos puntos
```cypher
MATCH path = (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*1..6]-(end:Room {name: 'City of Tears'})
RETURN COUNT(DISTINCT path) as TotalCaminos
```

### Ver algunos de los caminos posibles
```cypher
MATCH path = (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*1..5]-(end:Room {name: 'City of Tears'})
WHERE length(path) <= 4
RETURN path, length(path) as longitud
ORDER BY longitud
LIMIT 10
```

### Ver todos los caminos cortos (máximo 4 pasos)
```cypher
MATCH path = (start:Room {name: 'Forgotten Crossroads'})-[:CONNECTS_TO*1..4]-(end:Room {name: 'The Abyss'})
RETURN path, 
  [node in nodes(path) | node.name] as Ruta,
  length(path) as Pasos
ORDER BY Pasos
LIMIT 15
```

---

## 🔄 7. Hamiltonian Path - Visitar Todos los Nodos

### Ver si existe un camino que conecte muchas salas
```cypher
MATCH path = (start:Room)-[:CONNECTS_TO*10..18]-(end:Room)
WITH path, nodes(path) as nodos
WHERE size(nodos) = size(apoc.coll.toSet(nodos))  // Todos únicos
RETURN path, length(path) as longitud
ORDER BY longitud DESC
LIMIT 5
```

### Alternativa simple - Ver el camino más largo sin repetir
```cypher
MATCH path = (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*]-(end:Room)
WITH path, nodes(path) as allNodes
WHERE size(allNodes) = size(apoc.coll.toSet(allNodes))
RETURN path, size(allNodes) as nodosVisitados
ORDER BY nodosVisitados DESC
LIMIT 1
```

---

## ⚡ 8. Visualizar Viajes Rápidos (Fast Travel)

### Ver solo las estaciones de viaje rápido
```cypher
MATCH (r:Room {isFastTravel: true})
RETURN r
```

### Ver conexiones entre Fast Travel
```cypher
MATCH (r1:Room {isFastTravel: true})-[:CONNECTS_TO]-(r2:Room {isFastTravel: true})
RETURN r1, r2
```

### Ver cómo Fast Travel conecta el mapa
```cypher
MATCH (ft:Room {isFastTravel: true})
OPTIONAL MATCH path = (ft)-[:CONNECTS_TO]-(other:Room)
RETURN ft, path
```

---

## 📊 9. Análisis del Grafo

### Nodos más conectados (hubs)
```cypher
MATCH (r:Room)
OPTIONAL MATCH (r)-[rel:CONNECTS_TO]-()
WITH r, COUNT(DISTINCT rel) as grado
RETURN r.name as Sala, grado/2 as Conexiones
ORDER BY Conexiones DESC
LIMIT 10
```

### Diámetro del grafo (distancia máxima)
```cypher
MATCH (r1:Room), (r2:Room)
WHERE id(r1) < id(r2)
MATCH path = shortestPath((r1)-[:CONNECTS_TO*]-(r2))
WITH r1, r2, length(path) as dist
ORDER BY dist DESC
LIMIT 1
RETURN r1.name as Desde, r2.name as Hasta, dist as DistanciaMaxima
```

### Componentes conexas (¿está todo conectado?)
```cypher
MATCH (r:Room)
WITH collect(r) as allRooms
UNWIND allRooms as room1
UNWIND allRooms as room2
WHERE id(room1) < id(room2)
OPTIONAL MATCH path = shortestPath((room1)-[:CONNECTS_TO*]-(room2))
WITH room1, room2, path IS NOT NULL as conectado
WHERE NOT conectado
RETURN room1.name as Sala1, room2.name as Sala2
```

---

## 🎯 10. Queries Avanzadas para Presentación

### Mapa completo con etiquetas de área
```cypher
MATCH (r:Room)
OPTIONAL MATCH (r)-[rel:CONNECTS_TO]-(other:Room)
RETURN r, rel, other
```

### Subgrafo de un área específica
```cypher
MATCH (r:Room {area: 'City of Tears'})
OPTIONAL MATCH path = (r)-[:CONNECTS_TO*1..2]-(nearby:Room)
RETURN path
```

### Ver el "camino crítico" (camino más largo)
```cypher
MATCH path = (r1:Room)-[:CONNECTS_TO*]-(r2:Room)
WHERE id(r1) < id(r2)
WITH path, length(path) as len
ORDER BY len DESC
LIMIT 5
RETURN path, len as Longitud
```

### Rutas alternativas entre dos puntos
```cypher
MATCH (start:Room {name: 'Dirtmouth'}), (end:Room {name: 'Ancient Basin'})
MATCH path = (start)-[:CONNECTS_TO*]-(end)
WHERE length(path) <= 8
WITH path, [n in nodes(path) | n.name] as ruta
RETURN DISTINCT ruta, length(path) as pasos
ORDER BY pasos
LIMIT 10
```

---

## 🔧 11. Queries para Testing/Debugging

### Ver si hay salas desconectadas
```cypher
MATCH (r:Room)
WHERE NOT (r)-[:CONNECTS_TO]-()
RETURN r.name as SalaDesconectada
```

### Contar conexiones totales
```cypher
MATCH ()-[r:CONNECTS_TO]-()
RETURN COUNT(r) as TotalConexiones
```

### Ver duplicados (no debería haber)
```cypher
MATCH (r:Room)
WITH r.name as nombre, COUNT(r) as cantidad
WHERE cantidad > 1
RETURN nombre, cantidad
```

### Ver todas las áreas únicas
```cypher
MATCH (r:Room)
RETURN DISTINCT r.area as Area, COUNT(r) as CantidadSalas
ORDER BY CantidadSalas DESC
```

---

## 🎮 12. Queries Temáticas de Hollow Knight

### Ruta desde la superficie al abismo
```cypher
MATCH path = shortestPath(
  (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*]-(end:Room {name: 'The Abyss'})
)
RETURN path, 
  [n in nodes(path) | n.name] as Ruta,
  length(path) as Profundidad
```

### Explorar desde Forgotten Crossroads (hub central)
```cypher
MATCH (hub:Room {name: 'Forgotten Crossroads'})
OPTIONAL MATCH path = (hub)-[:CONNECTS_TO*1..3]-(nearby:Room)
RETURN path
```

### Ver las áreas más alejadas entre sí
```cypher
MATCH (r1:Room), (r2:Room)
WHERE id(r1) < id(r2)
MATCH path = shortestPath((r1)-[:CONNECTS_TO*]-(r2))
WITH r1, r2, length(path) as dist
ORDER BY dist DESC
LIMIT 5
RETURN 
  r1.name as Sala1, 
  r2.name as Sala2, 
  dist as Distancia,
  path
```

---

## 💡 Tips para Neo4j Browser

### Cambiar colores de los nodos por propiedad
1. Hacer click en un nodo
2. En el panel izquierdo, seleccionar el color
3. Configurar por `area` o `isFastTravel`

### Expandir/Contraer nodos
- **Doble click** en un nodo: Expande sus vecinos
- **Click derecho** → Expand: Ver más conexiones

### Ajustar el layout
- **Arrastrar nodos** para reorganizar
- **Ctrl + Scroll**: Zoom in/out
- **Botón de layout** (arriba): Auto-organizar

### Ejecutar múltiples queries
```cypher
// Query 1: Ver el grafo base
MATCH (r:Room)
OPTIONAL MATCH (r)-[rel:CONNECTS_TO]-(other:Room)
RETURN r, rel, other;

// Query 2: Highlight camino específico (ejecutar después)
MATCH path = shortestPath(
  (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*]-(end:Room {name: 'The Abyss'})
)
RETURN path;
```

---

## 📌 Queries Recomendadas para Presentación

### 1. Vista general del mapa
```cypher
MATCH (r:Room)
OPTIONAL MATCH path = (r)-[:CONNECTS_TO]-(other:Room)
RETURN r, path
```

### 2. Camino más corto (Dijkstra visual)
```cypher
MATCH path = shortestPath(
  (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*]-(end:Room {name: 'The Abyss'})
)
RETURN path
```

### 3. Exploración BFS por niveles
```cypher
MATCH path = (start:Room {name: 'Forgotten Crossroads'})-[:CONNECTS_TO*1..3]-(end:Room)
RETURN path
LIMIT 30
```

### 4. Red de Fast Travel
```cypher
MATCH (ft:Room {isFastTravel: true})
OPTIONAL MATCH path = (ft)-[:CONNECTS_TO]-(other:Room {isFastTravel: true})
RETURN ft, path
```

### 5. Árbol de expansión (Prim/Kruskal simulado)
```cypher
MATCH (r:Room)
WITH collect(r) as rooms
UNWIND rooms as room
MATCH path = shortestPath((room)-[:CONNECTS_TO*]-(other:Room))
WHERE id(room) < id(other)
RETURN path
LIMIT 17
```

---

## 🚀 Comandos Rápidos

```cypher
// Limpiar vista
:clear

// Ver esquema
CALL db.schema.visualization()

// Contar todo
MATCH (n) RETURN count(n) as TotalNodos
```

---

📅 **Última actualización:** Octubre 2025  
🎮 **Proyecto:** TPO Programación 3 - Hollow Knight Graph  
💡 **Tip:** Ejecutá estas queries en Neo4j Browser (http://localhost:7474)
