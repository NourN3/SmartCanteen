
package com.example.msavailability.repositories;

import com.example.msavailability.entities.Disponibilite;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface DisponibiliteRepository extends JpaRepository<Disponibilite, Long> {

    List<Disponibilite> findByDate(LocalDate date);

    Optional<Disponibilite> findByPlatIdAndDate(Long platId, LocalDate date);

    List<Disponibilite> findByPlatId(Long platId);

    boolean existsByPlatIdAndDate(Long platId, LocalDate date);
    @Query(value = """
    SELECT *
    FROM disponibilite
    WHERE id = :id
    FOR UPDATE
    """, nativeQuery = true)
    Optional<Disponibilite> findByIdForUpdate(@Param("id") Long id);
    @Query(value = """
        SELECT *
        FROM disponibilite
        WHERE plat_id = :platId
        AND date = :date
        FOR UPDATE
        """, nativeQuery = true)
    Optional<Disponibilite> findByPlatIdAndDateForUpdate(
            @Param("platId") Long platId,
            @Param("date") LocalDate date
    );
}
