package com.example.msmenu.entities;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;

@Entity
@Table(
        name = "menu_plat",
        uniqueConstraints = {
                @UniqueConstraint(
                        columnNames = {"menu_id", "plat_id"}
                )
        }
)
@Getter
@Setter
@NoArgsConstructor
public class MenuPlat {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "menu_id", nullable = false)
    private Menu menu;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "plat_id", nullable = false)
    private Plat plat;
}
