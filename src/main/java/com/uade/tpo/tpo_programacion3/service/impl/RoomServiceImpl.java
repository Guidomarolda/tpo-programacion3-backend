package com.uade.tpo.tpo_programacion3.service.impl;

import com.uade.tpo.tpo_programacion3.dto.*;
import com.uade.tpo.tpo_programacion3.entity.Room;
import com.uade.tpo.tpo_programacion3.exception.ResourceNotFoundException;
import com.uade.tpo.tpo_programacion3.repository.RoomRepository;
import com.uade.tpo.tpo_programacion3.service.RoomService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@Transactional
public class RoomServiceImpl implements RoomService {
    
    @Autowired
    private RoomRepository roomRepository;
    
    @Override
    @Transactional(readOnly = true)
    public List<RoomDTO> getAllRooms() {
        return roomRepository.findAll().stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }
    
    @Override
    @Transactional(readOnly = true)
    public Optional<RoomDTO> getRoomById(Long id) {
        return roomRepository.findById(id)
                .map(this::convertToDTO);
    }
    
    @Override
    @Transactional(readOnly = true)
    public Optional<RoomDTO> getRoomByName(String name) {
        return roomRepository.findByName(name)
                .map(this::convertToDTO);
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<RoomDTO> getRoomsByArea(String area) {
        return roomRepository.findByArea(area).stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<RoomDTO> getFastTravelRooms() {
        return roomRepository.findByIsFastTravel(true).stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }
    
    @Override
    public RoomDTO createRoom(CreateRoomRequest request) {
        Room room = new Room();
        room.setName(request.getName());
        room.setArea(request.getArea());
        room.setIsFastTravel(request.getIsFastTravel() != null ? request.getIsFastTravel() : false);
        
        Room savedRoom = roomRepository.save(room);
        
        // Si es fast travel, conectar automáticamente con otros fast travels
        if (savedRoom.getIsFastTravel()) {
            connectToOtherFastTravels(savedRoom);
        }
        
        return convertToDTO(savedRoom);
    }
    
    @Override
    public Optional<RoomDTO> updateRoom(Long id, CreateRoomRequest request) {
        return roomRepository.findById(id)
                .map(room -> {
                    boolean wasFastTravel = room.getIsFastTravel();
                    
                    room.setName(request.getName());
                    room.setArea(request.getArea());
                    room.setIsFastTravel(request.getIsFastTravel() != null ? request.getIsFastTravel() : false);
                    
                    Room updatedRoom = roomRepository.save(room);
                    
                    // Manejar cambio de fast travel status
                    if (!wasFastTravel && updatedRoom.getIsFastTravel()) {
                        connectToOtherFastTravels(updatedRoom);
                    } else if (wasFastTravel && !updatedRoom.getIsFastTravel()) {
                        disconnectFromFastTravels(updatedRoom);
                    }
                    
                    return convertToDTO(updatedRoom);
                });
    }
    
    @Override
    public boolean deleteRoom(Long id) {
        if (roomRepository.existsById(id)) {
            roomRepository.deleteById(id);
            return true;
        }
        return false;
    }
    
    @Override
    public void clearDatabase() {
        roomRepository.deleteAllNodes();
    }
    
    @Override
    public void createConnection(Long roomId1, Long roomId2) {
        Room room1 = roomRepository.findById(roomId1)
                .orElseThrow(() -> new ResourceNotFoundException("Room", "id", roomId1));
        Room room2 = roomRepository.findById(roomId2)
                .orElseThrow(() -> new ResourceNotFoundException("Room", "id", roomId2));
        
        room1.addConnection(room2);
        roomRepository.save(room1);
    }
    
    @Override
    public void removeConnection(Long roomId1, Long roomId2) {
        Room room1 = roomRepository.findById(roomId1)
                .orElseThrow(() -> new ResourceNotFoundException("Room", "id", roomId1));
        Room room2 = roomRepository.findById(roomId2)
                .orElseThrow(() -> new ResourceNotFoundException("Room", "id", roomId2));
        
        room1.removeConnection(room2);
        roomRepository.save(room1);
    }
    
    @Override
    public void connectAllFastTravelRooms() {
        List<Room> fastTravelRooms = roomRepository.findByIsFastTravel(true);
        
        for (int i = 0; i < fastTravelRooms.size(); i++) {
            for (int j = i + 1; j < fastTravelRooms.size(); j++) {
                Room room1 = fastTravelRooms.get(i);
                Room room2 = fastTravelRooms.get(j);
                room1.addConnection(room2);
            }
        }
        
        roomRepository.saveAll(fastTravelRooms);
    }
    
    @Override
    @Transactional(readOnly = true)
    public long countRooms() {
        return roomRepository.count();
    }
    
    @Override
    @Transactional(readOnly = true)
    public long countConnections() {
        long totalConnections = roomRepository.findAll().stream()
                .mapToLong(room -> room.getConnectedRooms().size())
                .sum();
        
        // Dividir por 2 porque las conexiones son bidireccionales
        return totalConnections / 2;
    }
    
    private void connectToOtherFastTravels(Room fastTravelRoom) {
        List<Room> otherFastTravels = roomRepository.findByIsFastTravel(true).stream()
                .filter(r -> !r.getId().equals(fastTravelRoom.getId()))
                .collect(Collectors.toList());
        
        for (Room other : otherFastTravels) {
            fastTravelRoom.addConnection(other);
        }
        
        if (!otherFastTravels.isEmpty()) {
            roomRepository.save(fastTravelRoom);
        }
    }
    
    private void disconnectFromFastTravels(Room room) {
        List<Room> fastTravels = roomRepository.findByIsFastTravel(true);
        
        for (Room fastTravel : fastTravels) {
            room.removeConnection(fastTravel);
        }
        
        roomRepository.save(room);
    }
    
    private RoomDTO convertToDTO(Room room) {
        return new RoomDTO(
                room.getId(),
                room.getName(),
                room.getArea(),
                room.getIsFastTravel()
        );
    }
}
