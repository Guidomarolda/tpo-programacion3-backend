package com.uade.tpo.tpo_programacion3.entity;

import org.springframework.data.neo4j.core.schema.GeneratedValue;
import org.springframework.data.neo4j.core.schema.Id;
import org.springframework.data.neo4j.core.schema.Node;
import org.springframework.data.neo4j.core.schema.Relationship;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.util.HashSet;
import java.util.Set;

/**
 * Representa una habitación en el mapa de Hollow Knight
 */
@Node
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Room {
    
    @Id
    @GeneratedValue
    private Long id;
    
    private String name;
    private String area;
    private Boolean isFastTravel;
    
    /**
     * Conexiones normales entre habitaciones (no dirigidas)
     */
    @Relationship(type = "CONNECTS_TO", direction = Relationship.Direction.OUTGOING)
    private Set<Room> connectedRooms = new HashSet<>();
    
    /**
     * Constructor para crear una habitación nueva
     */
    public Room(String name, String area, Boolean isFastTravel) {
        this.name = name;
        this.area = area;
        this.isFastTravel = isFastTravel != null ? isFastTravel : false;
        this.connectedRooms = new HashSet<>();
    }
    
    /**
     * Agrega una conexión bidireccional entre habitaciones
     */
    public void addConnection(Room room) {
        if (room != null && !room.equals(this)) {
            this.connectedRooms.add(room);
            room.getConnectedRooms().add(this);
        }
    }
    
    /**
     * Remueve una conexión bidireccional entre habitaciones
     */
    public void removeConnection(Room room) {
        if (room != null) {
            this.connectedRooms.remove(room);
            room.getConnectedRooms().remove(this);
        }
    }
    
    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Room)) return false;
        Room room = (Room) o;
        return id != null && id.equals(room.getId());
    }
    
    @Override
    public int hashCode() {
        return getClass().hashCode();
    }
    
    @Override
    public String toString() {
        return "Room{" +
                "id=" + id +
                ", name='" + name + '\'' +
                ", area='" + area + '\'' +
                ", isFastTravel=" + isFastTravel +
                '}';
    }
}
