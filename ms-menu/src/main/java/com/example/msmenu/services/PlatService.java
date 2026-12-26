package com.example.msmenu.services;

import com.example.msmenu.dto.PlatRequestDTO;
import com.example.msmenu.dto.PlatResponseDTO;

import java.util.List;

public interface PlatService {

    PlatResponseDTO ajouterPlat(PlatRequestDTO dto);

    List<PlatResponseDTO> getAllPlats();

    List<PlatResponseDTO> getPlatsActifs();

    PlatResponseDTO getPlatById(Long id);

    PlatResponseDTO modifierPlat(Long id, PlatRequestDTO dto);

    void supprimerPlat(Long id);
}
