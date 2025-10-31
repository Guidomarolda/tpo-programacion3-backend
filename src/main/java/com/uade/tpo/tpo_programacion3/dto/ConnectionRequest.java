package com.uade.tpo.tpo_programacion3.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class ConnectionRequest {
    private Long roomId1;
    private Long roomId2;
}
