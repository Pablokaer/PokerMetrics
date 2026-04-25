package com.pokermetrics.entity;

import com.pokermetrics.enums.RiskTolerance;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.UpdateTimestamp;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "user_settings")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(of = "id")
public class UserSettings {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false, unique = true)
    private User user;

    @Column(nullable = false)
    @Builder.Default
    private String currency = "EUR";

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private RiskTolerance riskTolerance = RiskTolerance.RECOMMENDED;

    private BigDecimal monthlyGoal;

    @Column(nullable = false)
    @Builder.Default
    private BigDecimal initialBankroll = BigDecimal.ZERO;

    @Builder.Default
    private Boolean darkMode = false;

    @UpdateTimestamp
    private Instant updatedAt;
}
