package com.example.msmenu.services;

import com.example.msmenu.dto.PlatRequestDTO;
import com.example.msmenu.dto.PlatResponseDTO;
import com.example.msmenu.entities.Plat;
import com.example.msmenu.mapper.PlatMapper;
import com.example.msmenu.repositories.PlatRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Transactional
public class ServicePlat implements PlatService {

    private final PlatRepository platRepository;

    public ServicePlat(PlatRepository platRepository) {
        this.platRepository = platRepository;
    }

    @Override
    public PlatResponseDTO ajouterPlat(PlatRequestDTO dto) {

        if (platRepository.existsByNomIgnoreCase(dto.getNom())) {
            throw new RuntimeException("Ce plat existe déjà");
        }

        Plat plat = new Plat();
        plat.setNom(dto.getNom());
        plat.setDescription(dto.getDescription());
        plat.setPrix(dto.getPrix());
        plat.setImage(dto.getImage());
        plat.setCategorie(dto.getCategorie());

        if (dto.getActif() != null) {
            plat.setActif(dto.getActif());
        }

        return PlatMapper.toDTO(platRepository.save(plat));
    }

    @Override
    @Transactional(readOnly = true)
    public List<PlatResponseDTO> getAllPlats() {
        return platRepository.findAll()
                .stream()
                .map(PlatMapper::toDTO)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<PlatResponseDTO> getPlatsActifs() {
        return platRepository.findByActifTrue()
                .stream()
                .map(PlatMapper::toDTO)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public PlatResponseDTO getPlatById(Long id) {
        Plat plat = platRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Plat introuvable"));

        return PlatMapper.toDTO(plat);
    }

    @Override
    public PlatResponseDTO modifierPlat(Long id, PlatRequestDTO dto) {
        Plat plat = platRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Plat introuvable"));

        boolean nomChange = !plat.getNom().equalsIgnoreCase(dto.getNom());

        if (nomChange && platRepository.existsByNomIgnoreCase(dto.getNom())) {
            throw new RuntimeException("Ce nom de plat existe déjà");
        }

        plat.setNom(dto.getNom());
        plat.setDescription(dto.getDescription());
        plat.setPrix(dto.getPrix());
        plat.setImage(dto.getImage());
        plat.setCategorie(dto.getCategorie());

        if (dto.getActif() != null) {
            plat.setActif(dto.getActif());
        }

        return PlatMapper.toDTO(platRepository.save(plat));
    }

    @Override
    public void supprimerPlat(Long id) {
        Plat plat = platRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Plat introuvable"));

        // Suppression logique : désactivation du plat
        plat.setActif(false);
        platRepository.save(plat);
    }
}