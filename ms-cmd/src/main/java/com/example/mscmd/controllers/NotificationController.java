package com.example.mscmd.controllers;

import com.example.mscmd.entities.Notification;
import com.example.mscmd.services.NotificationService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/notifications")
@RequiredArgsConstructor
public class NotificationController {

    private final NotificationService notificationService;

    @GetMapping
    public List<Notification> getNotifications(Authentication authentication) {

        Long clientId = (Long) authentication.getPrincipal();

        return notificationService.getNotificationsByClient(clientId);
    }

    @PatchMapping("/{id}/lue")
    public void marquerCommeLue(
            @PathVariable Long id,
            Authentication authentication) {

        Long clientId = (Long) authentication.getPrincipal();

        notificationService.marquerCommeLue(id, clientId);
    }
}