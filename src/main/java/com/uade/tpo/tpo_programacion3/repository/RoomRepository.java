package com.uade.tpo.tpo_programacion3.repository;

import com.uade.tpo.tpo_programacion3.entity.Room;
import org.springframework.data.neo4j.repository.Neo4jRepository;
import org.springframework.data.neo4j.repository.query.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface RoomRepository extends Neo4jRepository<Room, Long> {
    
    Optional<Room> findByName(String name);
    
    List<Room> findByArea(String area);
    
    List<Room> findByIsFastTravel(Boolean isFastTravel);
    
    @Query("MATCH (n) DETACH DELETE n")
    void deleteAllNodes();
    
    @Query("MATCH (r:Room) RETURN r")
    List<Room> findAllRooms();
    
    @Query("MATCH (r:Room) OPTIONAL MATCH (r)-[rel:CONNECTS_TO]-(connected:Room) RETURN r, collect(rel), collect(connected)")
    List<Room> findAllRoomsWithConnections();
}
