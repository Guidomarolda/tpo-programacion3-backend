package com.uade.tpo.tpo_programacion3.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class EdgeDTO {
    private String from;
    private String to;
    private Integer weight;
}
