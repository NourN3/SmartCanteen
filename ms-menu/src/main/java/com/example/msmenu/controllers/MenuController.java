package com.example.msmenu.controllers;

import com.example.msmenu.dto.MenuRequestDTO;
import com.example.msmenu.dto.MenuResponseDTO;
import com.example.msmenu.services.MenuService;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/menus")
public class MenuController {

    private final MenuService menuService;

    public MenuController(MenuService menuService) {
        this.menuService = menuService;
    }

    // Créer un menu
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public MenuResponseDTO creerMenu(@Valid @RequestBody MenuRequestDTO dto) {
        return menuService.creerMenu(dto);
    }

    // Consulter tous les menus
    @GetMapping
    public List<MenuResponseDTO> getAllMenus() {
        return menuService.getAllMenus();
    }

    // Consulter un menu par ID
    @GetMapping("/{id}")
    public MenuResponseDTO getMenuById(@PathVariable Long id) {
        return menuService.getMenuById(id);
    }

    // Consulter un menu par date
    @GetMapping("/date/{date}")
    public MenuResponseDTO getMenuByDate(@PathVariable LocalDate date) {
        return menuService.getMenuByDate(date);
    }

    // Modifier un menu
    @PutMapping("/{id}")
    public MenuResponseDTO modifierMenu(
            @PathVariable Long id,
            @Valid @RequestBody MenuRequestDTO dto) {
        return menuService.modifierMenu(id, dto);
    }

    // Ajouter un plat à un menu
    @PostMapping("/{menuId}/plats/{platId}")
    public MenuResponseDTO ajouterPlatAuMenu(
            @PathVariable Long menuId,
            @PathVariable Long platId) {
        return menuService.ajouterPlatAuMenu(menuId, platId);
    }

    // Retirer un plat d'un menu
    @DeleteMapping("/{menuId}/plats/{platId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void retirerPlatDuMenu(
            @PathVariable Long menuId,
            @PathVariable Long platId) {
        menuService.retirerPlatDuMenu(menuId, platId);
    }

    // Publier un menu
    @PatchMapping("/{id}/publier")
    public MenuResponseDTO publierMenu(@PathVariable Long id) {
        return menuService.publierMenu(id);
    }

    // Annuler un menu
    @PatchMapping("/{id}/annuler")
    public MenuResponseDTO annulerMenu(@PathVariable Long id) {
        return menuService.annulerMenu(id);
    }

    // Supprimer définitivement un menu brouillon
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void supprimerMenu(@PathVariable Long id) {
        menuService.supprimerMenu(id);
    }
}