# Mapa de Hollow Knight - Visualización del Grafo

## 🗺️ Estructura del Grafo Implementado

```
                    ╔═══════════════╗
                    ║   Dirtmouth   ║ ⚡ (Fast Travel)
                    ║   (Area: 0)   ║
                    ╚═══════╤═══════╝
                            │
                            │ CONNECTS_TO
                            │
                    ╔═══════▼═══════╗
                    ║  Kings Pass   ║
                    ║   (Area: 1)   ║
                    ╚═══════╤═══════╝
                            │
                            │ CONNECTS_TO
                            │
            ╔═══════════════▼═══════════════╗
            ║   Forgotten Crossroads        ║
            ║        (Area: 2)              ║
            ╚═══╤═════════╤══════════╤══════╝
                │         │          │
      ┌─────────┘         │          └──────────┐
      │                   │                     │
      │                   │                     │
      │                   │                     │
╔═════▼═══════╗  ╔════════▼═══════╗  ╔═════════▼════════╗
║  Greenpath  ║  ║ City of Tears  ║  ║  Crystal Peak    ║
║  (Area: 3)  ║  ║   (Area: 4)    ║  ║    (Area: 5)     ║
╚═════╤═══════╝  ╚════════════════╝  ╚══════════════════╝
      │          ⚡ (Fast Travel)
      │
      │ CONNECTS_TO
      │
╔═════▼═════════╗
║ Fungal Wastes ║
║   (Area: 6)   ║
╚═══════════════╝
```

## 📊 Estadísticas del Grafo

- **Total de Nodos (Rooms):** 7
- **Total de Aristas (Connections):** 6
- **Puntos de Viaje Rápido:** 2 (Dirtmouth, City of Tears)
- **Tipo de Grafo:** No dirigido, no ponderado
- **Conectividad:** Completamente conexo

## 🔗 Lista de Conexiones

1. **Dirtmouth** ↔️ **Kings Pass**
2. **Kings Pass** ↔️ **Forgotten Crossroads** 
3. **Forgotten Crossroads** ↔️ **Greenpath**
4. **Forgotten Crossroads** ↔️ **City of Tears**
5. **Forgotten Crossroads** ↔️ **Crystal Peak**
6. **Greenpath** ↔️ **Fungal Wastes**

## 🎮 Características Especiales

### Puntos de Viaje Rápido ⚡
Los puntos marcados con ⚡ están conectados automáticamente entre sí:
- **Dirtmouth** ↔️ **City of Tears** (conexión automática)

### Hub Central
**Forgotten Crossroads** actúa como el hub principal del mapa con 3 conexiones directas.

## 📐 Propiedades del Grafo

### Grado de Nodos
- **Dirtmouth:** Grado 2 (Kings Pass, City of Tears*)
- **Kings Pass:** Grado 2 (Dirtmouth, Forgotten Crossroads)
- **Forgotten Crossroads:** Grado 3 (Kings Pass, Greenpath, City of Tears, Crystal Peak)
- **Greenpath:** Grado 2 (Forgotten Crossroads, Fungal Wastes)
- **City of Tears:** Grado 2 (Forgotten Crossroads, Dirtmouth*)
- **Crystal Peak:** Grado 1 (Forgotten Crossroads)
- **Fungal Wastes:** Grado 1 (Greenpath)

*Conexión automática de fast travel

### Caminos Interesantes

**Camino más corto Dirtmouth → Fungal Wastes:**
```
Dirtmouth → Kings Pass → Forgotten Crossroads → Greenpath → Fungal Wastes
(4 saltos)
```

**Camino alternativo usando Fast Travel:**
```
Dirtmouth → City of Tears → Forgotten Crossroads → Greenpath → Fungal Wastes
(4 saltos)
```

### Árbol de Expansión Mínima (MST)
```
Peso total: 6
Aristas incluidas: 6 (todas, ya que el grafo es mínimamente conexo)
```

## 🎯 Ejemplos de Algoritmos Ejecutados

### BFS - Camino más corto
```
Query: Dirtmouth → City of Tears
Resultado: [Dirtmouth, City of Tears]
Distancia: 1 (usando fast travel)
Tiempo: ~5ms
```

### DFS - Búsqueda en profundidad
```
Query: Dirtmouth → Fungal Wastes
Resultado: [Dirtmouth, Kings Pass, Forgotten Crossroads, Greenpath, Fungal Wastes]
Distancia: 4
Tiempo: ~3ms
```

### Dijkstra - Camino óptimo
```
Query: Crystal Peak → Fungal Wastes
Resultado: [Crystal Peak, Forgotten Crossroads, Greenpath, Fungal Wastes]
Distancia: 3
Tiempo: ~4ms
```

## 🧪 Visualización en Neo4j Browser

Para ver el grafo en Neo4j Browser, ejecuta:
```cypher
MATCH (r:Room)-[c:CONNECTS_TO]-(r2:Room) 
RETURN r, c, r2
```

### Resultado en Neo4j Browser:
- **Nodos azules:** Habitaciones normales
- **Nodos con borde especial:** Puntos de viaje rápido
- **Líneas:** Conexiones bidireccionales

## 📝 Notas de Implementación

1. **Relaciones Bidireccionales:** Todas las conexiones son no dirigidas
2. **Auto-conexión Fast Travel:** Los puntos de viaje rápido se conectan automáticamente al crearse
3. **IDs Internos:** Neo4j asigna IDs internos que pueden no ser consecutivos después de borrar nodos
4. **Peso de Aristas:** Todas las aristas tienen peso 1 (grafo no ponderado)

---

**Generado automáticamente por el sistema de grafos de Hollow Knight**
**TPO Programación III - UADE 2025**
