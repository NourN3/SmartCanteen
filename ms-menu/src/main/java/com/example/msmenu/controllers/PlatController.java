package com.example.msmenu.controllers;

import com.example.msmenu.dto.PlatRequestDTO;
import com.example.msmenu.dto.PlatResponseDTO;
import com.example.msmenu.services.PlatService;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/plats")
public class PlatController {

    private final PlatService platService;

    public PlatController(PlatService platService) {
        this.platService = platService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public PlatResponseDTO ajouterPlat(@Valid @RequestBody PlatRequestDTO dto) {
        return platService.ajouterPlat(dto);
    }

    @GetMapping
    public List<PlatResponseDTO> getAllPlats() {
        return platService.getAllPlats();
    }

    @GetMapping("/actifs")
    public List<PlatResponseDTO> getPlatsActifs() {
        return platService.getPlatsActifs();
    }

    @GetMapping("/{id}")
    public PlatResponseDTO getPlatById(@PathVariable Long id) {
        return platService.getPlatById(id);
    }

    @PutMapping("/{id}")
    public PlatResponseDTO modifierPlat(
            @PathVariable Long id,
            @Valid @RequestBody PlatRequestDTO dto) {
        return platService.modifierPlat(id, dto);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void supprimerPlat(@PathVariable Long id) {
        platService.supprimerPlat(id);
    }
}