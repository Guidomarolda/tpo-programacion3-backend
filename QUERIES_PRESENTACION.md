# 🎯 Queries para Presentación - Neo4j Browser

Estas son las mejores queries para demostrar visualmente los algoritmos en tu presentación.

---

## 📊 Las 5 Mejores Queries Visuales

### 1️⃣ Vista General del Mapa Completo
**Muestra:** Todos los nodos y conexiones del mapa de Hollow Knight

```cypher
MATCH (r:Room)
OPTIONAL MATCH path = (r)-[:CONNECTS_TO]-(other:Room)
RETURN r, path
```

**Qué verás:** Las 18 áreas conectadas en un grafo completo con ~33 conexiones.

**💡 Tip importante:** Si ves "true/false" en los nodos en lugar de nombres:
1. Click en cualquier nodo
2. En el panel lateral (abajo), click en el ícono de **configuración** ⚙️
3. Cambiar **Caption** de `isFastTravel` a `name`
4. Los nombres aparecerán en todos los nodos

---

### 2️⃣ Dijkstra Visual - Camino Más Corto
**Muestra:** El camino óptimo desde la superficie hasta las profundidades

```cypher
MATCH path = shortestPath(
  (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*]-(end:Room {name: 'The Abyss'})
)
RETURN path
```

**Qué verás:** Una línea resaltada mostrando el camino más corto: Dirtmouth → King's Pass → Forgotten Crossroads → City of Tears → Royal Waterways → Ancient Basin → The Abyss

**Alternativas para probar:**
```cypher
// Dirtmouth a Deepnest
MATCH path = shortestPath(
  (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*]-(end:Room {name: 'Deepnest'})
)
RETURN path
```

```cypher
// Forgotten Crossroads a Queen's Gardens
MATCH path = shortestPath(
  (start:Room {name: 'Forgotten Crossroads'})-[:CONNECTS_TO*]-(end:Room {name: "Queen's Gardens"})
)
RETURN path
```

---

### 3️⃣ BFS - Exploración por Niveles
**Muestra:** Cómo BFS explora el grafo por "niveles de distancia"

```cypher
MATCH path = (start:Room {name: 'Forgotten Crossroads'})-[:CONNECTS_TO*1..3]-(end:Room)
RETURN path
LIMIT 30
```

**Qué verás:** Forgotten Crossroads como hub central conectado a múltiples áreas en diferentes niveles.

**Variante - Ver niveles específicos:**
```cypher
// Nivel 1: Vecinos directos
MATCH path = (start:Room {name: 'Forgotten Crossroads'})-[:CONNECTS_TO*1]-(nearby:Room)
RETURN path
```

```cypher
// Nivel 2: A dos pasos
MATCH path = (start:Room {name: 'Forgotten Crossroads'})-[:CONNECTS_TO*2]-(nearby:Room)
RETURN path
LIMIT 20
```

---

### 4️⃣ Múltiples Caminos - Dynamic Programming
**Muestra:** Todas las rutas posibles entre dos puntos (máximo 5 pasos)

```cypher
MATCH path = (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*1..5]-(end:Room {name: 'City of Tears'})
WHERE length(path) <= 4
RETURN path
LIMIT 15
```

**Qué verás:** Múltiples caminos diferentes resaltados simultáneamente, mostrando todas las formas de llegar.

**Ver la lista de rutas:**
```cypher
MATCH path = (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*1..5]-(end:Room {name: 'City of Tears'})
WHERE length(path) <= 4
WITH path, [n in nodes(path) | n.name] as ruta
RETURN DISTINCT ruta, length(path) as pasos
ORDER BY pasos
LIMIT 10
```

---

### 5️⃣ Árbol de Expansión Mínima (MST) - Prim/Kruskal
**Muestra:** Cómo conectar todos los nodos con el mínimo de conexiones (sin ciclos)

```cypher
MATCH (r:Room)
WITH collect(r) as rooms
UNWIND rooms as room
MATCH path = shortestPath((room)-[:CONNECTS_TO*]-(other:Room))
WHERE id(room) < id(other)
RETURN path
LIMIT 17
```

**Qué verás:** Un "árbol" que conecta las 18 áreas usando solo 17 conexiones (sin ciclos redundantes).

**Alternativa más simple:**
```cypher
MATCH path = (r1:Room)-[:CONNECTS_TO*]-(r2:Room)
WHERE id(r1) < id(r2)
WITH path, length(path) as dist
ORDER BY dist
RETURN path
LIMIT 17
```

---

## ⚡ BONUS: Red de Viajes Rápidos (Fast Travel Network)

**Muestra:** Las 4 estaciones de viaje rápido y cómo están interconectadas

```cypher
MATCH (ft:Room {isFastTravel: true})
OPTIONAL MATCH path = (ft)-[:CONNECTS_TO]-(other:Room)
RETURN ft, path
```

**Qué verás:** 
- 🔵 **Dirtmouth** (superficie)
- 🔵 **City of Tears** (ciudad)
- 🔵 **Queen's Gardens** (jardines)
- 🔵 **Resting Grounds** (cementerio)

Todas conectadas entre sí por viajes rápidos + sus conexiones normales.

**Ver SOLO las conexiones entre Fast Travel:**
```cypher
MATCH (ft1:Room {isFastTravel: true})-[:CONNECTS_TO]-(ft2:Room {isFastTravel: true})
WHERE id(ft1) < id(ft2)
RETURN ft1, ft2
```

**Ver estadísticas de Fast Travel:**
```cypher
MATCH (ft:Room {isFastTravel: true})
OPTIONAL MATCH (ft)-[rel:CONNECTS_TO]-()
RETURN 
  ft.name as Estacion,
  ft.area as Area,
  COUNT(DISTINCT rel)/2 as Conexiones
ORDER BY Conexiones DESC
```

---

## 🎨 Tips para la Presentación en Neo4j Browser

### ⚠️ IMPORTANTE: Mostrar Nombres en los Nodos
**Si ves "true" o "false" en lugar de nombres:**
1. Ejecutá cualquier query que muestre nodos
2. **Click en un nodo rosa** (cualquiera)
3. En el panel lateral (abajo), buscá el ícono **⚙️ (configuración)**
4. En **"Caption"** seleccioná **`name`**
5. ¡Listo! Ahora todos los nodos muestran su nombre

### Personalizar Colores:
1. Ejecutá la query del mapa completo
2. Click en cualquier nodo rosa
3. En el panel lateral: cambiar color por propiedad
4. Seleccionar `isFastTravel` → Fast Travel en verde, resto en azul
5. O seleccionar `area` → cada área con un color

### Reorganizar el Layout:
- **Arrastrar nodos** manualmente para mejorar la visualización
- **Botón "Refresh"** (arriba) para auto-organizar
- **Zoom**: Ctrl + scroll del mouse
- **Pan**: Click y arrastrar el fondo

### Ejecutar Queries en Secuencia:
1. **Query 1:** Mapa completo (contexto general)
2. **Query 2:** Dijkstra Dirtmouth → The Abyss (camino más corto)
3. **Query 3:** BFS desde Forgotten Crossroads (exploración)
4. **Query 4:** Red de Fast Travel (característica especial)
5. **Query 5:** MST (optimización)

### Limpiar la Vista:
```cypher
:clear
```

---

## 📊 Queries Adicionales Útiles

### Ver el nodo más conectado (hub)
```cypher
MATCH (r:Room)
OPTIONAL MATCH (r)-[rel:CONNECTS_TO]-()
WITH r, COUNT(DISTINCT rel) as grado
RETURN r.name as Sala, grado/2 as Conexiones
ORDER BY Conexiones DESC
LIMIT 5
```

### Distancias desde Dirtmouth a todos los puntos
```cypher
MATCH (start:Room {name: 'Dirtmouth'})
MATCH (end:Room)
WHERE start <> end
MATCH path = shortestPath((start)-[:CONNECTS_TO*]-(end))
RETURN 
  end.name as Destino,
  length(path) as Distancia,
  [n in nodes(path) | n.name] as Ruta
ORDER BY Distancia
```

### Caminos alternativos (varias rutas entre dos puntos)
```cypher
MATCH (start:Room {name: 'Dirtmouth'}), (end:Room {name: 'Ancient Basin'})
MATCH path = (start)-[:CONNECTS_TO*]-(end)
WHERE length(path) <= 8
WITH path, [n in nodes(path) | n.name] as ruta
RETURN DISTINCT ruta, length(path) as pasos
ORDER BY pasos
LIMIT 8
```

---

## 🚀 Orden Recomendado para la Demo

### Inicio - Mostrar el Problema:
```cypher
MATCH (r:Room)
RETURN r.name as Sala, r.area as Area
ORDER BY r.name
```

### 1. Contexto - El Mapa:
```cypher
MATCH (r:Room)
OPTIONAL MATCH path = (r)-[:CONNECTS_TO]-(other:Room)
RETURN r, path
```

### 2. Dijkstra - Camino Óptimo:
```cypher
MATCH path = shortestPath(
  (start:Room {name: 'Dirtmouth'})-[:CONNECTS_TO*]-(end:Room {name: 'The Abyss'})
)
RETURN path
```

### 3. BFS - Exploración:
```cypher
MATCH path = (start:Room {name: 'Forgotten Crossroads'})-[:CONNECTS_TO*1..3]-(end:Room)
RETURN path
LIMIT 30
```

### 4. Fast Travel - Feature Especial:
```cypher
MATCH (ft:Room {isFastTravel: true})
OPTIONAL MATCH path = (ft)-[:CONNECTS_TO]-(other:Room)
RETURN ft, path
```

### 5. MST - Optimización:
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

## 💡 Script de Presentación Sugerido

**"Hoy les voy a mostrar cómo implementé 11 algoritmos de grafos usando el mapa de Hollow Knight."**

1. **"Aquí tenemos el mapa completo con 18 áreas y 33 conexiones."** *(Query 1)*

2. **"El algoritmo de Dijkstra encuentra el camino más corto. Por ejemplo, de Dirtmouth al Abyss."** *(Query 2)*

3. **"BFS explora por niveles. Desde Forgotten Crossroads podemos ver cómo se expande."** *(Query 3)*

4. **"Implementé un sistema de viajes rápidos que conecta automáticamente 4 estaciones clave."** *(Query 6)*

5. **"Prim y Kruskal optimizan la red, conectando todo con el mínimo de conexiones."** *(Query 5)*

**"Todo está documentado, con tests automatizados, y accesible vía API REST."**

---

📅 **Última actualización:** Octubre 2025  
🎮 **Proyecto:** TPO Programación 3 - Hollow Knight Graph Algorithms  
🌐 **Neo4j Browser:** http://localhost:7474  
📚 **Documentación completa:** Ver `NEO4J_QUERIES_ALGORITMOS.md`
