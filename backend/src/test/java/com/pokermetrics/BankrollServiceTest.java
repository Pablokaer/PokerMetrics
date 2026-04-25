package com.pokermetrics;

import com.pokermetrics.entity.Tournament;
import com.pokermetrics.entity.UserSettings;
import com.pokermetrics.enums.Period;
import com.pokermetrics.enums.TournamentType;
import com.pokermetrics.repository.TournamentRepository;
import com.pokermetrics.repository.UserSettingsRepository;
import com.pokermetrics.service.BankrollService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class BankrollServiceTest {

    @Mock TournamentRepository tournamentRepository;
    @Mock UserSettingsRepository settingsRepository;
    @InjectMocks BankrollService bankrollService;

    private UUID userId;
    private UserSettings settings;

    @BeforeEach
    void setUp() {
        userId = UUID.randomUUID();
        settings = UserSettings.builder()
            .initialBankroll(new BigDecimal("1000.00"))
            .build();
        when(settingsRepository.findByUserId(userId)).thenReturn(Optional.of(settings));
        when(tournamentRepository.getDailyNetByUserId(eq(userId), any())).thenReturn(List.of());
    }

    @Test
    void getDashboard_withNoTournaments_returnsInitialBankroll() {
        when(tournamentRepository.findByUserIdAndFromDate(eq(userId), any())).thenReturn(List.of());

        var result = bankrollService.getDashboard(userId, Period.DAYS_30);

        assertThat(result.currentBankroll()).isEqualByComparingTo("1000.00");
        assertThat(result.netProfit()).isEqualByComparingTo("0.00");
        assertThat(result.roi()).isEqualByComparingTo("0.00");
        assertThat(result.tournamentsPlayed()).isZero();
    }

    @Test
    void getDashboard_withWinningTournaments_calculatesCorrectly() {
        var t1 = buildTournament(new BigDecimal("50"), 1, new BigDecimal("200"));
        var t2 = buildTournament(new BigDecimal("50"), 1, new BigDecimal("0"));
        when(tournamentRepository.findByUserIdAndFromDate(eq(userId), any())).thenReturn(List.of(t1, t2));

        var result = bankrollService.getDashboard(userId, Period.DAYS_30);

        // net = 200 - 100 = 100
        assertThat(result.netProfit()).isEqualByComparingTo("100.00");
        // roi = (100/100) * 100 = 100%
        assertThat(result.roi()).isEqualByComparingTo("100.00");
        // itm = 1/2 = 50%
        assertThat(result.itm()).isEqualByComparingTo("50.00");
        // bankroll = 1000 + 100 = 1100
        assertThat(result.currentBankroll()).isEqualByComparingTo("1100.00");
    }

    private Tournament buildTournament(BigDecimal buyIn, int entries, BigDecimal prize) {
        return Tournament.builder()
            .id(UUID.randomUUID())
            .buyIn(buyIn)
            .entries(entries)
            .prizeWon(prize)
            .tournamentType(TournamentType.MTT)
            .playedAt(LocalDate.now())
            .build();
    }
}
