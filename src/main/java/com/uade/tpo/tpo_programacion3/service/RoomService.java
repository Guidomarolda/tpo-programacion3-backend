package com.uade.tpo.tpo_programacion3.service;

import com.uade.tpo.tpo_programacion3.dto.*;
import com.uade.tpo.tpo_programacion3.entity.Room;

import java.util.List;
import java.util.Optional;

public interface RoomService {
    
    // CRUD Operations
    List<RoomDTO> getAllRooms();
    Optional<RoomDTO> getRoomById(Long id);
    Optional<RoomDTO> getRoomByName(String name);
    List<RoomDTO> getRoomsByArea(String area);
    List<RoomDTO> getFastTravelRooms();
    RoomDTO createRoom(CreateRoomRequest request);
    Optional<RoomDTO> updateRoom(Long id, CreateRoomRequest request);
    boolean deleteRoom(Long id);
    void clearDatabase();
    
    // Connection Management
    void createConnection(Long roomId1, Long roomId2);
    void removeConnection(Long roomId1, Long roomId2);
    void connectAllFastTravelRooms();
    
    // Graph Info
    long countRooms();
    long countConnections();
}
