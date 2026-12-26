
package com.example.msmenu.events;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class MenuAnnuleEvent {

    private Long menuId;
    private String titre;
    private LocalDate date;
}
