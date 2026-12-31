package com.example.msmenu.services;

import com.example.msmenu.dto.MenuRequestDTO;
import com.example.msmenu.dto.MenuResponseDTO;
import com.example.msmenu.entities.Menu;
import com.example.msmenu.entities.MenuPlat;
import com.example.msmenu.entities.Plat;
import com.example.msmenu.entities.StatutMenu;
import com.example.msmenu.events.MenuEventPublisher;
import com.example.msmenu.events.MenuAnnuleEvent;
import com.example.msmenu.exceptions.BusinessException;
import com.example.msmenu.exceptions.ResourceNotFoundException;
import com.example.msmenu.mapper.MenuMapper;
import com.example.msmenu.repositories.MenuRepository;
import com.example.msmenu.repositories.MenuPlatRepository;
import com.example.msmenu.repositories.PlatRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;


@Service
@Transactional
public class ServiceMenu implements MenuService {

    private final MenuRepository menuRepository;
    private final MenuPlatRepository menuPlatRepository;
    private final PlatRepository platRepository;
    private final MenuEventPublisher menuEventPublisher;

    public ServiceMenu(
            MenuRepository menuRepository,
            MenuPlatRepository menuPlatRepository,
            PlatRepository platRepository,
            MenuEventPublisher menuEventPublisher) {

        this.menuRepository = menuRepository;
        this.menuPlatRepository = menuPlatRepository;
        this.platRepository = platRepository;
        this.menuEventPublisher = menuEventPublisher;
    }

    // Vérifier que le menu n'est pas annulé
    private void verifierMenuNonAnnule(Menu menu) {
        if (menu.getStatut() == StatutMenu.ANNULE) {
            throw new BusinessException(
                    "Impossible de modifier un menu annulé");
        }
    }

    @Override
    public MenuResponseDTO ajouterPlatAuMenu(Long menuId, Long platId) {

        Menu menu = menuRepository.findById(menuId)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Menu introuvable"));

        verifierMenuNonAnnule(menu);

        Plat plat = platRepository.findById(platId)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Plat introuvable"));

        if (!plat.isActif()) {
            throw new BusinessException("Ce plat est désactivé");
        }

        if (menuPlatRepository.existsByMenu_IdAndPlat_Id(menuId, platId)) {
            throw new BusinessException("Ce plat existe déjà dans le menu");
        }

        MenuPlat menuPlat = new MenuPlat();
        menuPlat.setMenu(menu);
        menuPlat.setPlat(plat);

        menuPlatRepository.save(menuPlat);

        return MenuMapper.toDTO(
                menu,
                menuPlatRepository.findByMenu_Id(menuId)
        );
    }

    @Override
    public void retirerPlatDuMenu(Long menuId, Long platId) {

        Menu menu = menuRepository.findById(menuId)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Menu introuvable"));

        verifierMenuNonAnnule(menu);

        if (!menuPlatRepository.existsByMenu_IdAndPlat_Id(menuId, platId)) {
            throw new ResourceNotFoundException(
                    "Ce plat n'existe pas dans ce menu");
        }

        menuPlatRepository.deleteByMenu_IdAndPlat_Id(menuId, platId);
    }

    @Override
    public MenuResponseDTO publierMenu(Long id) {

        Menu menu = menuRepository.findById(id)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Menu introuvable"));

        if (menu.getStatut() != StatutMenu.BROUILLON) {
            throw new BusinessException(
                    "Seul un menu brouillon peut être publié");
        }

        List<MenuPlat> menuPlats = menuPlatRepository.findByMenu_Id(id);

        if (menuPlats.isEmpty()) {
            throw new BusinessException(
                    "Impossible de publier un menu vide");
        }

        boolean contientPlatInactif = menuPlats.stream()
                .anyMatch(mp -> !mp.getPlat().isActif());

        if (contientPlatInactif) {
            throw new BusinessException(
                    "Le menu contient un plat désactivé");
        }

        menu.setStatut(StatutMenu.PUBLIE);

        Menu savedMenu = menuRepository.save(menu);

        return MenuMapper.toDTO(savedMenu, menuPlats);
    }

    @Override
    public MenuResponseDTO annulerMenu(Long id) {

        Menu menu = menuRepository.findById(id)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Menu introuvable"));

        if (menu.getStatut() != StatutMenu.PUBLIE) {
            throw new BusinessException(
                    "Seul un menu publié peut être annulé");
        }

        menu.setStatut(StatutMenu.ANNULE);

        Menu savedMenu = menuRepository.save(menu);

        // Publication de l'événement RabbitMQ
        MenuAnnuleEvent event = new MenuAnnuleEvent(
                savedMenu.getId(),
                savedMenu.getTitre(),
                savedMenu.getDate()
        );

        menuEventPublisher.publierMenuAnnule(event);

        return MenuMapper.toDTO(
                savedMenu,
                menuPlatRepository.findByMenu_Id(id)
        );
    }

    @Override
    public MenuResponseDTO modifierMenu(Long id, MenuRequestDTO dto) {

        Menu menu = menuRepository.findById(id)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Menu introuvable"));

        verifierMenuNonAnnule(menu);

        if (dto.getDate().isBefore(LocalDate.now())) {
            throw new BusinessException(
                    "La date du menu doit être dans le futur");
        }

        if (menuRepository.existsByDateAndStatutNot(
                dto.getDate(), StatutMenu.ANNULE)) {
            throw new BusinessException(
                    "Un menu actif existe déjà pour cette date");
        }

        menu.setDate(dto.getDate());
        menu.setTitre(dto.getTitre());

        Menu savedMenu = menuRepository.save(menu);

        return MenuMapper.toDTO(
                savedMenu,
                menuPlatRepository.findByMenu_Id(id)
        );
    }

    @Override
    public void supprimerMenu(Long id) {

        Menu menu = menuRepository.findById(id)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Menu introuvable"));

        if (menu.getStatut() != StatutMenu.BROUILLON) {
            throw new BusinessException(
                    "Seul un menu brouillon peut être supprimé définitivement");
        }

        List<MenuPlat> menuPlats = menuPlatRepository.findByMenu_Id(id);

        // Supprimer uniquement les associations, pas les plats
        menuPlatRepository.deleteAll(menuPlats);

        menuRepository.delete(menu);
    }

    @Override
    public MenuResponseDTO creerMenu(MenuRequestDTO dto) {

        if (dto.getDate().isBefore(LocalDate.now())) {
            throw new BusinessException(
                    "La date du menu doit être dans le futur");
        }

        if (menuRepository.existsByDateAndStatutNot(
                dto.getDate(), StatutMenu.ANNULE)) {
            throw new BusinessException(
                    "Un menu actif existe déjà pour cette date");
        }

        Menu menu = new Menu();

        menu.setDate(dto.getDate());
        menu.setTitre(dto.getTitre());
        menu.setStatut(StatutMenu.BROUILLON);

        Menu savedMenu = menuRepository.save(menu);

        return MenuMapper.toDTO(savedMenu, List.of());
    }

    @Override
    public List<MenuResponseDTO> getAllMenus() {

        return menuRepository.findAll()
                .stream()
                .map(menu -> MenuMapper.toDTO(
                        menu,
                        menuPlatRepository.findByMenu_Id(menu.getId())
                ))
                .toList();
    }

    @Override
    public MenuResponseDTO getMenuById(Long id) {

        Menu menu = menuRepository.findById(id)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Menu introuvable"));

        List<MenuPlat> menuPlats =
                menuPlatRepository.findByMenu_Id(id);

        return MenuMapper.toDTO(menu, menuPlats);
    }

    @Override
    public MenuResponseDTO getMenuByDate(LocalDate date) {

        Menu menu = menuRepository.findByDate(date)
                .orElseThrow(() ->
                        new ResourceNotFoundException(
                                "Aucun menu trouvé pour cette date"));

        List<MenuPlat> menuPlats =
                menuPlatRepository.findByMenu_Id(menu.getId());

        return MenuMapper.toDTO(menu, menuPlats);
    }
}
