package com.uade.tpo.tpo_programacion3.controller;

import com.uade.tpo.tpo_programacion3.dto.*;
import com.uade.tpo.tpo_programacion3.exception.ResourceNotFoundException;
import com.uade.tpo.tpo_programacion3.service.RoomService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controller para gestión de habitaciones (Rooms) del mapa de Hollow Knight
 */
@RestController
@RequestMapping("/api/rooms")
@CrossOrigin(origins = "*")
public class RoomController {
    
    @Autowired
    private RoomService roomService;
    
    /**
     * GET /api/rooms - Obtener todas las habitaciones
     */
    @GetMapping
    public ResponseEntity<List<RoomDTO>> getAllRooms() {
        List<RoomDTO> rooms = roomService.getAllRooms();
        return ResponseEntity.ok(rooms);
    }
    
    /**
     * GET /api/rooms/{id} - Obtener habitación por ID
     */
    @GetMapping("/{id}")
    public ResponseEntity<RoomDTO> getRoomById(@PathVariable Long id) {
        RoomDTO room = roomService.getRoomById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Room", "id", id));
        return ResponseEntity.ok(room);
    }
    
    /**
     * GET /api/rooms/name/{name} - Obtener habitación por nombre
     */
    @GetMapping("/name/{name}")
    public ResponseEntity<RoomDTO> getRoomByName(@PathVariable String name) {
        RoomDTO room = roomService.getRoomByName(name)
                .orElseThrow(() -> new ResourceNotFoundException("Room", "name", name));
        return ResponseEntity.ok(room);
    }
    
    /**
     * GET /api/rooms/area/{area} - Obtener habitaciones por área
     */
    @GetMapping("/area/{area}")
    public ResponseEntity<List<RoomDTO>> getRoomsByArea(@PathVariable String area) {
        List<RoomDTO> rooms = roomService.getRoomsByArea(area);
        return ResponseEntity.ok(rooms);
    }
    
    /**
     * GET /api/rooms/fast-travel - Obtener todas las habitaciones con viaje rápido
     */
    @GetMapping("/fast-travel")
    public ResponseEntity<List<RoomDTO>> getFastTravelRooms() {
        List<RoomDTO> rooms = roomService.getFastTravelRooms();
        return ResponseEntity.ok(rooms);
    }
    
    /**
     * POST /api/rooms - Crear una nueva habitación
     */
    @PostMapping
    public ResponseEntity<RoomDTO> createRoom(@RequestBody CreateRoomRequest request) {
        RoomDTO createdRoom = roomService.createRoom(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(createdRoom);
    }
    
    /**
     * PUT /api/rooms/{id} - Actualizar una habitación
     */
    @PutMapping("/{id}")
    public ResponseEntity<RoomDTO> updateRoom(
            @PathVariable Long id, 
            @RequestBody CreateRoomRequest request) {
        RoomDTO updatedRoom = roomService.updateRoom(id, request)
                .orElseThrow(() -> new ResourceNotFoundException("Room", "id", id));
        return ResponseEntity.ok(updatedRoom);
    }
    
    /**
     * DELETE /api/rooms/{id} - Eliminar una habitación
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteRoom(@PathVariable Long id) {
        boolean deleted = roomService.deleteRoom(id);
        if (!deleted) {
            throw new ResourceNotFoundException("Room", "id", id);
        }
        return ResponseEntity.noContent().build();
    }
    
    /**
     * POST /api/rooms/connections - Crear conexión entre dos habitaciones
     */
    @PostMapping("/connections")
    public ResponseEntity<String> createConnection(@RequestBody ConnectionRequest request) {
        roomService.createConnection(request.getRoomId1(), request.getRoomId2());
        return ResponseEntity.ok("Connection created successfully");
    }
    
    /**
     * DELETE /api/rooms/connections - Eliminar conexión entre dos habitaciones
     */
    @DeleteMapping("/connections")
    public ResponseEntity<String> removeConnection(@RequestBody ConnectionRequest request) {
        roomService.removeConnection(request.getRoomId1(), request.getRoomId2());
        return ResponseEntity.ok("Connection removed successfully");
    }
    
    /**
     * POST /api/rooms/fast-travel/connect-all - Conectar todos los puntos de viaje rápido
     */
    @PostMapping("/fast-travel/connect-all")
    public ResponseEntity<String> connectAllFastTravels() {
        roomService.connectAllFastTravelRooms();
        return ResponseEntity.ok("All fast travel rooms connected successfully");
    }
    
    /**
     * GET /api/rooms/count - Contar total de habitaciones
     */
    @GetMapping("/count")
    public ResponseEntity<Long> countRooms() {
        long count = roomService.countRooms();
        return ResponseEntity.ok(count);
    }
    
    /**
     * GET /api/rooms/connections/count - Contar total de conexiones
     */
    @GetMapping("/connections/count")
    public ResponseEntity<Long> countConnections() {
        long count = roomService.countConnections();
        return ResponseEntity.ok(count);
    }
    
    /**
     * DELETE /api/rooms/clear - Limpiar toda la base de datos
     */
    @DeleteMapping("/clear")
    public ResponseEntity<String> clearDatabase() {
        roomService.clearDatabase();
        return ResponseEntity.ok("Database cleared successfully");
    }
}
