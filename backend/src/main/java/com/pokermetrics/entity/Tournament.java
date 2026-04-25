package com.pokermetrics.entity;

import com.pokermetrics.enums.TournamentType;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

@Entity
@Table(name = "tournaments")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(of = "id")
public class Tournament {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(nullable = false)
    private LocalDate playedAt;

    private String name;
    private String platform;

    @Column(nullable = false)
    private BigDecimal buyIn;

    @Builder.Default
    private Integer entries = 1;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private TournamentType tournamentType = TournamentType.MTT;

    private Integer resultPosition;

    @Builder.Default
    private BigDecimal prizeWon = BigDecimal.ZERO;

    @Column(columnDefinition = "TEXT")
    private String notes;

    @CreationTimestamp
    private Instant createdAt;

    @UpdateTimestamp
    private Instant updatedAt;

    // Computed helpers
    public BigDecimal getTotalInvested() {
        return buyIn.multiply(BigDecimal.valueOf(entries));
    }

    public boolean isItm() {
        return prizeWon != null && prizeWon.compareTo(BigDecimal.ZERO) > 0;
    }

    public BigDecimal getNetResult() {
        return prizeWon.subtract(getTotalInvested());
    }
}
