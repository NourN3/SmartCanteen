package com.example.msauth.repositories;

import com.example.msauth.entities.RefreshToken;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface RefreshTokenRepository extends JpaRepository<RefreshToken, Long> {

    Optional<RefreshToken> findByToken(String token);

    Optional<RefreshToken> findByUtilisateur_Id(Long utilisateurId);

    void deleteByUtilisateur_Id(Long utilisateurId);
}