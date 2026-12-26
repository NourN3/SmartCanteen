package com.example.msauth.config;

import com.example.msauth.entities.Role;
import com.example.msauth.entities.Utilisateur;
import com.example.msauth.repositories.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

@Configuration
@RequiredArgsConstructor
public class DataInitializer {

    private final UtilisateurRepository utilisateurRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${app.admin.email}")
    private String adminEmail;

    @Value("${app.admin.password}")
    private String adminPassword;

    @Bean
    public CommandLineRunner initAdmin() {
        return args -> {

            if (!utilisateurRepository.existsByEmail(adminEmail)) {

                Utilisateur admin = Utilisateur.builder()
                        .nom("Administrateur")
                        .email(adminEmail)
                        .motDePasse(passwordEncoder.encode(adminPassword))
                        .role(Role.ADMIN)
                        .actif(true)
                        .build();

                utilisateurRepository.save(admin);
            }
        };
    }
}