package com.example.mscmd.repositories;

import com.example.mscmd.entities.Notification;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface NotificationRepository extends JpaRepository<Notification, Long> {

    List<Notification> findByClientIdOrderByDateCreationDesc(Long clientId);
}