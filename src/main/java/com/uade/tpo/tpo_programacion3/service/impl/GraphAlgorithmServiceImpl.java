package com.uade.tpo.tpo_programacion3.service.impl;

import com.uade.tpo.tpo_programacion3.dto.*;
import com.uade.tpo.tpo_programacion3.entity.Room;
import com.uade.tpo.tpo_programacion3.exception.ResourceNotFoundException;
import com.uade.tpo.tpo_programacion3.repository.RoomRepository;
import com.uade.tpo.tpo_programacion3.service.GraphAlgorithmService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@Transactional(readOnly = true)
public class GraphAlgorithmServiceImpl implements GraphAlgorithmService {
    
    @Autowired
    private RoomRepository roomRepository;
    
    private int comparisons = 0; // Para tracking de algoritmos de ordenamiento
    
    // ============= BFS - Breadth First Search =============
    @Override
    public PathResult bfs(String startRoomName, String endRoomName) {
        long startTime = System.currentTimeMillis();
        
        Map<String, Room> roomMap = buildRoomMap();
        Room start = roomMap.get(startRoomName);
        Room end = roomMap.get(endRoomName);
        
        if (start == null || end == null) {
            throw new ResourceNotFoundException("Room not found: " + 
                (start == null ? startRoomName : endRoomName));
        }
        
        Queue<Room> queue = new LinkedList<>();
        Map<Room, Room> parentMap = new HashMap<>();
        Set<Room> visited = new HashSet<>();
        
        queue.offer(start);
        visited.add(start);
        parentMap.put(start, null);
        
        while (!queue.isEmpty()) {
            Room current = queue.poll();
            
            if (current.equals(end)) {
                List<String> path = reconstructPath(parentMap, start, end);
                long executionTime = System.currentTimeMillis() - startTime;
                return new PathResult(path, path.size() - 1, "BFS", executionTime);
            }
            
            for (Room neighbor : current.getConnectedRooms()) {
                if (!visited.contains(neighbor)) {
                    visited.add(neighbor);
                    parentMap.put(neighbor, current);
                    queue.offer(neighbor);
                }
            }
        }
        
        long executionTime = System.currentTimeMillis() - startTime;
        return new PathResult(Collections.emptyList(), -1, "BFS", executionTime);
    }
    
    // ============= DFS - Depth First Search =============
    @Override
    public PathResult dfs(String startRoomName, String endRoomName) {
        long startTime = System.currentTimeMillis();
        
        Map<String, Room> roomMap = buildRoomMap();
        Room start = roomMap.get(startRoomName);
        Room end = roomMap.get(endRoomName);
        
        if (start == null || end == null) {
            throw new ResourceNotFoundException("Room not found: " + 
                (start == null ? startRoomName : endRoomName));
        }
        
        Set<Room> visited = new HashSet<>();
        Map<Room, Room> parentMap = new HashMap<>();
        
        if (dfsHelper(start, end, visited, parentMap)) {
            List<String> path = reconstructPath(parentMap, start, end);
            long executionTime = System.currentTimeMillis() - startTime;
            return new PathResult(path, path.size() - 1, "DFS", executionTime);
        }
        
        long executionTime = System.currentTimeMillis() - startTime;
        return new PathResult(Collections.emptyList(), -1, "DFS", executionTime);
    }
    
    private boolean dfsHelper(Room current, Room end, Set<Room> visited, Map<Room, Room> parentMap) {
        visited.add(current);
        
        if (current.equals(end)) {
            return true;
        }
        
        for (Room neighbor : current.getConnectedRooms()) {
            if (!visited.contains(neighbor)) {
                parentMap.put(neighbor, current);
                if (dfsHelper(neighbor, end, visited, parentMap)) {
                    return true;
                }
            }
        }
        
        return false;
    }
    
    // ============= Dijkstra - Shortest Path =============
    @Override
    public PathResult dijkstra(String startRoomName, String endRoomName) {
        long startTime = System.currentTimeMillis();
        
        Map<String, Room> roomMap = buildRoomMap();
        Room start = roomMap.get(startRoomName);
        Room end = roomMap.get(endRoomName);
        
        if (start == null || end == null) {
            throw new ResourceNotFoundException("Room not found: " + 
                (start == null ? startRoomName : endRoomName));
        }
        
        Map<Room, Integer> distances = new HashMap<>();
        Map<Room, Room> parentMap = new HashMap<>();
        PriorityQueue<RoomDistance> pq = new PriorityQueue<>(Comparator.comparingInt(rd -> rd.distance));
        Set<Room> visited = new HashSet<>();
        
        // Inicializar distancias
        for (Room room : roomMap.values()) {
            distances.put(room, Integer.MAX_VALUE);
        }
        distances.put(start, 0);
        pq.offer(new RoomDistance(start, 0));
        
        while (!pq.isEmpty()) {
            RoomDistance current = pq.poll();
            Room currentRoom = current.room;
            
            if (visited.contains(currentRoom)) continue;
            visited.add(currentRoom);
            
            if (currentRoom.equals(end)) {
                List<String> path = reconstructPath(parentMap, start, end);
                long executionTime = System.currentTimeMillis() - startTime;
                return new PathResult(path, distances.get(end), "Dijkstra", executionTime);
            }
            
            for (Room neighbor : currentRoom.getConnectedRooms()) {
                if (!visited.contains(neighbor)) {
                    int newDist = distances.get(currentRoom) + 1; // peso 1 para todas las aristas
                    
                    if (newDist < distances.get(neighbor)) {
                        distances.put(neighbor, newDist);
                        parentMap.put(neighbor, currentRoom);
                        pq.offer(new RoomDistance(neighbor, newDist));
                    }
                }
            }
        }
        
        long executionTime = System.currentTimeMillis() - startTime;
        return new PathResult(Collections.emptyList(), -1, "Dijkstra", executionTime);
    }
    
    // Helper class for Dijkstra
    private static class RoomDistance {
        Room room;
        int distance;
        
        RoomDistance(Room room, int distance) {
            this.room = room;
            this.distance = distance;
        }
    }
    
    // ============= Prim - Minimum Spanning Tree =============
    @Override
    public GraphResult prim() {
        long startTime = System.currentTimeMillis();
        
        List<Room> allRooms = roomRepository.findAllRoomsWithConnections();
        if (allRooms.isEmpty()) {
            return new GraphResult(Collections.emptyList(), 0, "Prim", 
                System.currentTimeMillis() - startTime);
        }
        
        Set<Room> inMST = new HashSet<>();
        List<EdgeDTO> mstEdges = new ArrayList<>();
        PriorityQueue<Edge> pq = new PriorityQueue<>(Comparator.comparingInt(e -> e.weight));
        
        // Comenzar con el primer nodo
        Room start = allRooms.get(0);
        inMST.add(start);
        
        // Agregar todas las aristas del nodo inicial
        for (Room neighbor : start.getConnectedRooms()) {
            pq.offer(new Edge(start, neighbor, 1));
        }
        
        int totalWeight = 0;
        
        while (!pq.isEmpty() && inMST.size() < allRooms.size()) {
            Edge edge = pq.poll();
            
            if (inMST.contains(edge.to)) continue;
            
            inMST.add(edge.to);
            mstEdges.add(new EdgeDTO(edge.from.getName(), edge.to.getName(), edge.weight));
            totalWeight += edge.weight;
            
            for (Room neighbor : edge.to.getConnectedRooms()) {
                if (!inMST.contains(neighbor)) {
                    pq.offer(new Edge(edge.to, neighbor, 1));
                }
            }
        }
        
        long executionTime = System.currentTimeMillis() - startTime;
        return new GraphResult(mstEdges, totalWeight, "Prim", executionTime);
    }
    
    // ============= Kruskal - Minimum Spanning Tree =============
    @Override
    public GraphResult kruskal() {
        long startTime = System.currentTimeMillis();
        
        List<Room> allRooms = roomRepository.findAllRoomsWithConnections();
        if (allRooms.isEmpty()) {
            return new GraphResult(Collections.emptyList(), 0, "Kruskal", 
                System.currentTimeMillis() - startTime);
        }
        
        // Obtener todas las aristas
        List<Edge> edges = new ArrayList<>();
        Set<String> processedEdges = new HashSet<>();
        
        for (Room room : allRooms) {
            for (Room connected : room.getConnectedRooms()) {
                String edgeKey = getEdgeKey(room, connected);
                if (!processedEdges.contains(edgeKey)) {
                    edges.add(new Edge(room, connected, 1));
                    processedEdges.add(edgeKey);
                }
            }
        }
        
        // Ordenar aristas por peso (todas tienen peso 1, pero mantenemos la estructura)
        edges.sort(Comparator.comparingInt(e -> e.weight));
        
        // Union-Find
        UnionFind uf = new UnionFind(allRooms);
        List<EdgeDTO> mstEdges = new ArrayList<>();
        int totalWeight = 0;
        
        for (Edge edge : edges) {
            if (uf.union(edge.from, edge.to)) {
                mstEdges.add(new EdgeDTO(edge.from.getName(), edge.to.getName(), edge.weight));
                totalWeight += edge.weight;
            }
        }
        
        long executionTime = System.currentTimeMillis() - startTime;
        return new GraphResult(mstEdges, totalWeight, "Kruskal", executionTime);
    }
    
    // Helper classes for MST algorithms
    private static class Edge {
        Room from;
        Room to;
        int weight;
        
        Edge(Room from, Room to, int weight) {
            this.from = from;
            this.to = to;
            this.weight = weight;
        }
    }
    
    private static class UnionFind {
        Map<Room, Room> parent = new HashMap<>();
        Map<Room, Integer> rank = new HashMap<>();
        
        UnionFind(List<Room> rooms) {
            for (Room room : rooms) {
                parent.put(room, room);
                rank.put(room, 0);
            }
        }
        
        Room find(Room room) {
            if (!parent.get(room).equals(room)) {
                parent.put(room, find(parent.get(room)));
            }
            return parent.get(room);
        }
        
        boolean union(Room room1, Room room2) {
            Room root1 = find(room1);
            Room root2 = find(room2);
            
            if (root1.equals(root2)) return false;
            
            if (rank.get(root1) < rank.get(root2)) {
                parent.put(root1, root2);
            } else if (rank.get(root1) > rank.get(root2)) {
                parent.put(root2, root1);
            } else {
                parent.put(root2, root1);
                rank.put(root1, rank.get(root1) + 1);
            }
            
            return true;
        }
    }
    
    // ============= Greedy Algorithm - Graph Coloring =============
    @Override
    public GraphResult greedyColoring() {
        long startTime = System.currentTimeMillis();
        
        List<Room> allRooms = roomRepository.findAllRoomsWithConnections();
        if (allRooms.isEmpty()) {
            return new GraphResult(Collections.emptyList(), 0, "Greedy Coloring", 
                System.currentTimeMillis() - startTime);
        }
        
        Map<Room, Integer> colors = new HashMap<>();
        List<EdgeDTO> colorAssignments = new ArrayList<>();
        
        for (Room room : allRooms) {
            Set<Integer> neighborColors = new HashSet<>();
            
            for (Room neighbor : room.getConnectedRooms()) {
                if (colors.containsKey(neighbor)) {
                    neighborColors.add(colors.get(neighbor));
                }
            }
            
            // Asignar el primer color disponible
            int color = 0;
            while (neighborColors.contains(color)) {
                color++;
            }
            
            colors.put(room, color);
            colorAssignments.add(new EdgeDTO(room.getName(), "Color", color));
        }
        
        int maxColor = colors.values().stream().max(Integer::compareTo).orElse(0) + 1;
        long executionTime = System.currentTimeMillis() - startTime;
        
        return new GraphResult(colorAssignments, maxColor, "Greedy Coloring", executionTime);
    }
    
    // ============= Dynamic Programming - All Paths with Memoization =============
    @Override
    public PathResult dynamicProgrammingPaths(String startRoomName, String endRoomName) {
        long startTime = System.currentTimeMillis();
        
        Map<String, Room> roomMap = buildRoomMap();
        Room start = roomMap.get(startRoomName);
        Room end = roomMap.get(endRoomName);
        
        if (start == null || end == null) {
            throw new ResourceNotFoundException("Room not found: " + 
                (start == null ? startRoomName : endRoomName));
        }
        
        Map<String, List<List<Room>>> memo = new HashMap<>();
        List<List<Room>> allPaths = dpFindAllPaths(start, end, new HashSet<>(), memo);
        
        // Retornar el camino más corto encontrado
        if (allPaths.isEmpty()) {
            long executionTime = System.currentTimeMillis() - startTime;
            return new PathResult(Collections.emptyList(), -1, 
                "Dynamic Programming (found 0 paths)", executionTime);
        }
        
        List<Room> shortestPath = allPaths.stream()
                .min(Comparator.comparingInt(List::size))
                .orElse(Collections.emptyList());
        
        List<String> pathNames = shortestPath.stream()
                .map(Room::getName)
                .collect(Collectors.toList());
        
        long executionTime = System.currentTimeMillis() - startTime;
        return new PathResult(pathNames, pathNames.size() - 1, 
            "Dynamic Programming (found " + allPaths.size() + " paths)", executionTime);
    }
    
    private List<List<Room>> dpFindAllPaths(Room current, Room end, Set<Room> visited, 
                                            Map<String, List<List<Room>>> memo) {
        List<List<Room>> paths = new ArrayList<>();
        
        if (current.equals(end)) {
            List<Room> path = new ArrayList<>();
            path.add(current);
            paths.add(path);
            return paths;
        }
        
        visited.add(current);
        
        for (Room neighbor : current.getConnectedRooms()) {
            if (!visited.contains(neighbor)) {
                List<List<Room>> subPaths = dpFindAllPaths(neighbor, end, visited, memo);
                
                for (List<Room> subPath : subPaths) {
                    List<Room> newPath = new ArrayList<>();
                    newPath.add(current);
                    newPath.addAll(subPath);
                    paths.add(newPath);
                }
            }
        }
        
        visited.remove(current);
        return paths;
    }
    
    // ============= Backtracking - Hamiltonian Path =============
    @Override
    public PathResult hamiltonianPath(String startRoomName) {
        long startTime = System.currentTimeMillis();
        
        Map<String, Room> roomMap = buildRoomMap();
        Room start = roomMap.get(startRoomName);
        
        if (start == null) {
            throw new ResourceNotFoundException("Room", "name", startRoomName);
        }
        
        List<Room> allRooms = new ArrayList<>(roomMap.values());
        List<Room> path = new ArrayList<>();
        Set<Room> visited = new HashSet<>();
        
        path.add(start);
        visited.add(start);
        
        if (hamiltonianPathHelper(start, allRooms, path, visited)) {
            List<String> pathNames = path.stream()
                    .map(Room::getName)
                    .collect(Collectors.toList());
            long executionTime = System.currentTimeMillis() - startTime;
            return new PathResult(pathNames, pathNames.size() - 1, "Hamiltonian Path (Backtracking)", executionTime);
        }
        
        long executionTime = System.currentTimeMillis() - startTime;
        return new PathResult(Collections.emptyList(), -1, "Hamiltonian Path (Backtracking) - Not found", executionTime);
    }
    
    private boolean hamiltonianPathHelper(Room current, List<Room> allRooms, List<Room> path, Set<Room> visited) {
        if (path.size() == allRooms.size()) {
            return true;
        }
        
        for (Room neighbor : current.getConnectedRooms()) {
            if (!visited.contains(neighbor)) {
                path.add(neighbor);
                visited.add(neighbor);
                
                if (hamiltonianPathHelper(neighbor, allRooms, path, visited)) {
                    return true;
                }
                
                // Backtrack
                path.remove(path.size() - 1);
                visited.remove(neighbor);
            }
        }
        
        return false;
    }
    
    // ============= Branch and Bound - Optimal Visit Order =============
    @Override
    public PathResult branchAndBound(String startRoomName, List<String> roomsToVisit) {
        long startTime = System.currentTimeMillis();
        
        Map<String, Room> roomMap = buildRoomMap();
        Room start = roomMap.get(startRoomName);
        
        if (start == null) {
            throw new ResourceNotFoundException("Room", "name", startRoomName);
        }
        
        List<Room> targetRooms = roomsToVisit.stream()
                .map(name -> {
                    Room room = roomMap.get(name);
                    if (room == null) {
                        throw new ResourceNotFoundException("Room", "name", name);
                    }
                    return room;
                })
                .collect(Collectors.toList());
        
        // Calcular distancias entre todos los pares de habitaciones
        Map<String, Integer> distances = new HashMap<>();
        for (int i = 0; i < targetRooms.size(); i++) {
            for (int j = i + 1; j < targetRooms.size(); j++) {
                Room r1 = targetRooms.get(i);
                Room r2 = targetRooms.get(j);
                int dist = bfsDistance(r1, r2);
                distances.put(getEdgeKey(r1, r2), dist);
            }
        }
        
        // Branch and Bound para encontrar el orden óptimo
        List<Room> bestPath = new ArrayList<>();
        bestPath.add(start);
        int[] minCost = {Integer.MAX_VALUE};
        
        branchAndBoundHelper(start, targetRooms, new ArrayList<>(), new HashSet<>(), 0, distances, bestPath, minCost);
        
        List<String> pathNames = bestPath.stream()
                .map(Room::getName)
                .collect(Collectors.toList());
        
        long executionTime = System.currentTimeMillis() - startTime;
        return new PathResult(pathNames, minCost[0], "Branch and Bound", executionTime);
    }
    
    private void branchAndBoundHelper(Room current, List<Room> targets, List<Room> currentPath, 
                                       Set<Room> visited, int currentCost, Map<String, Integer> distances,
                                       List<Room> bestPath, int[] minCost) {
        currentPath.add(current);
        visited.add(current);
        
        if (visited.size() == targets.size() + 1) { // +1 para incluir el nodo inicial
            if (currentCost < minCost[0]) {
                minCost[0] = currentCost;
                bestPath.clear();
                bestPath.addAll(currentPath);
            }
        } else {
            for (Room next : targets) {
                if (!visited.contains(next)) {
                    int dist = distances.getOrDefault(getEdgeKey(current, next), bfsDistance(current, next));
                    int newCost = currentCost + dist;
                    
                    // Poda: si el costo actual ya supera el mínimo, no continuar
                    if (newCost < minCost[0]) {
                        branchAndBoundHelper(next, targets, currentPath, visited, newCost, distances, bestPath, minCost);
                    }
                }
            }
        }
        
        // Backtrack
        currentPath.remove(currentPath.size() - 1);
        visited.remove(current);
    }
    
    // ============= QuickSort - Sort Rooms by Name =============
    @Override
    public SortResult quickSort() {
        long startTime = System.currentTimeMillis();
        comparisons = 0;
        
        List<Room> rooms = roomRepository.findAll();
        List<String> roomNames = rooms.stream()
                .map(Room::getName)
                .collect(Collectors.toList());
        
        quickSortHelper(roomNames, 0, roomNames.size() - 1);
        
        long executionTime = System.currentTimeMillis() - startTime;
        return new SortResult(roomNames, "QuickSort", executionTime, comparisons);
    }
    
    private void quickSortHelper(List<String> list, int low, int high) {
        if (low < high) {
            int pivotIndex = partition(list, low, high);
            quickSortHelper(list, low, pivotIndex - 1);
            quickSortHelper(list, pivotIndex + 1, high);
        }
    }
    
    private int partition(List<String> list, int low, int high) {
        String pivot = list.get(high);
        int i = low - 1;
        
        for (int j = low; j < high; j++) {
            comparisons++;
            if (list.get(j).compareTo(pivot) <= 0) {
                i++;
                Collections.swap(list, i, j);
            }
        }
        
        Collections.swap(list, i + 1, high);
        return i + 1;
    }
    
    // ============= MergeSort - Sort Rooms by Name =============
    @Override
    public SortResult mergeSort() {
        long startTime = System.currentTimeMillis();
        comparisons = 0;
        
        List<Room> rooms = roomRepository.findAll();
        List<String> roomNames = rooms.stream()
                .map(Room::getName)
                .collect(Collectors.toList());
        
        List<String> sorted = mergeSortHelper(roomNames);
        
        long executionTime = System.currentTimeMillis() - startTime;
        return new SortResult(sorted, "MergeSort", executionTime, comparisons);
    }
    
    private List<String> mergeSortHelper(List<String> list) {
        if (list.size() <= 1) {
            return list;
        }
        
        int mid = list.size() / 2;
        List<String> left = mergeSortHelper(new ArrayList<>(list.subList(0, mid)));
        List<String> right = mergeSortHelper(new ArrayList<>(list.subList(mid, list.size())));
        
        return merge(left, right);
    }
    
    private List<String> merge(List<String> left, List<String> right) {
        List<String> result = new ArrayList<>();
        int i = 0, j = 0;
        
        while (i < left.size() && j < right.size()) {
            comparisons++;
            if (left.get(i).compareTo(right.get(j)) <= 0) {
                result.add(left.get(i));
                i++;
            } else {
                result.add(right.get(j));
                j++;
            }
        }
        
        while (i < left.size()) {
            result.add(left.get(i));
            i++;
        }
        
        while (j < right.size()) {
            result.add(right.get(j));
            j++;
        }
        
        return result;
    }
    
    // ============= Helper Methods =============
    
    private Map<String, Room> buildRoomMap() {
        return roomRepository.findAllRoomsWithConnections().stream()
                .collect(Collectors.toMap(Room::getName, room -> room, (r1, r2) -> r1));
    }
    
    private List<String> reconstructPath(Map<Room, Room> parentMap, Room start, Room end) {
        List<String> path = new ArrayList<>();
        Room current = end;
        
        while (current != null) {
            path.add(0, current.getName());
            current = parentMap.get(current);
        }
        
        return path;
    }
    
    private String getEdgeKey(Room room1, Room room2) {
        long id1 = room1.getId();
        long id2 = room2.getId();
        return id1 < id2 ? id1 + "-" + id2 : id2 + "-" + id1;
    }
    
    private int bfsDistance(Room start, Room end) {
        if (start.equals(end)) return 0;
        
        Queue<Room> queue = new LinkedList<>();
        Map<Room, Integer> distances = new HashMap<>();
        
        queue.offer(start);
        distances.put(start, 0);
        
        while (!queue.isEmpty()) {
            Room current = queue.poll();
            int currentDist = distances.get(current);
            
            if (current.equals(end)) {
                return currentDist;
            }
            
            for (Room neighbor : current.getConnectedRooms()) {
                if (!distances.containsKey(neighbor)) {
                    distances.put(neighbor, currentDist + 1);
                    queue.offer(neighbor);
                }
            }
        }
        
        return Integer.MAX_VALUE;
    }
}
