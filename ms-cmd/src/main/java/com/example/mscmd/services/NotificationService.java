package com.example.mscmd.services;

import com.example.mscmd.entities.Notification;
import com.example.mscmd.repositories.NotificationRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class NotificationService {

    private final NotificationRepository notificationRepository;

    @Transactional(readOnly = true)
    public List<Notification> getNotificationsByClient(Long clientId) {
        return notificationRepository
                .findByClientIdOrderByDateCreationDesc(clientId);
    }

    public void marquerCommeLue(Long notificationId, Long clientId) {

        Notification notification = notificationRepository
                .findById(notificationId)
                .orElseThrow(() ->
                        new RuntimeException("Notification introuvable"));

        if (!notification.getClientId().equals(clientId)) {
            throw new RuntimeException("Accès non autorisé à cette notification");
        }

        notification.setLu(true);
        notificationRepository.save(notification);
    }
}