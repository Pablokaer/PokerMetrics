package com.pokermetrics.repository;

import com.pokermetrics.entity.Tournament;
import com.pokermetrics.enums.TournamentType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface TournamentRepository extends JpaRepository<Tournament, UUID> {

    Optional<Tournament> findByIdAndUserId(UUID id, UUID userId);

    // Paginated list with optional filters
    @Query("""
        SELECT t FROM Tournament t
        WHERE t.user.id = :userId
          AND (:fromDate IS NULL OR t.playedAt >= :fromDate)
          AND (:toDate IS NULL OR t.playedAt <= :toDate)
          AND (:type IS NULL OR t.tournamentType = :type)
          AND (:platform IS NULL OR LOWER(t.platform) = LOWER(:platform))
        ORDER BY t.playedAt DESC, t.createdAt DESC
        """)
    Page<Tournament> findByFilters(
        @Param("userId") UUID userId,
        @Param("fromDate") LocalDate fromDate,
        @Param("toDate") LocalDate toDate,
        @Param("type") TournamentType type,
        @Param("platform") String platform,
        Pageable pageable
    );

    // All tournaments for a user after a date (for calculations)
    @Query("""
        SELECT t FROM Tournament t
        WHERE t.user.id = :userId
          AND (:fromDate IS NULL OR t.playedAt >= :fromDate)
        ORDER BY t.playedAt ASC
        """)
    List<Tournament> findByUserIdAndFromDate(
        @Param("userId") UUID userId,
        @Param("fromDate") LocalDate fromDate
    );

    // Aggregate queries
    @Query("""
        SELECT COALESCE(SUM(t.prizeWon), 0)
        FROM Tournament t
        WHERE t.user.id = :userId
          AND (:fromDate IS NULL OR t.playedAt >= :fromDate)
        """)
    BigDecimal sumPrizesByUserId(@Param("userId") UUID userId, @Param("fromDate") LocalDate fromDate);

    @Query("""
        SELECT COALESCE(SUM(t.buyIn * t.entries), 0)
        FROM Tournament t
        WHERE t.user.id = :userId
          AND (:fromDate IS NULL OR t.playedAt >= :fromDate)
        """)
    BigDecimal sumInvestedByUserId(@Param("userId") UUID userId, @Param("fromDate") LocalDate fromDate);

    // Daily net profit for chart data
    @Query("""
        SELECT t.playedAt as date,
               SUM(t.prizeWon - (t.buyIn * t.entries)) as dailyNet
        FROM Tournament t
        WHERE t.user.id = :userId
          AND (:fromDate IS NULL OR t.playedAt >= :fromDate)
        GROUP BY t.playedAt
        ORDER BY t.playedAt ASC
        """)
    List<DailyNetProjection> getDailyNetByUserId(
        @Param("userId") UUID userId,
        @Param("fromDate") LocalDate fromDate
    );

    interface DailyNetProjection {
        LocalDate getDate();
        BigDecimal getDailyNet();
    }

    // Count for a period
    long countByUserIdAndPlayedAtAfter(UUID userId, LocalDate fromDate);
    long countByUserId(UUID userId);
}
