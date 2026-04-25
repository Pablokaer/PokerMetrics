package com.pokermetrics.dto;

import com.pokermetrics.enums.TournamentType;
import jakarta.validation.constraints.*;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import lombok.Builder;

@Builder
public class TournamentDTO {

    public record CreateRequest(
        @NotNull(message = "Date is required")
        LocalDate playedAt,

        @Size(max = 255)
        String name,

        @Size(max = 100)
        String platform,

        @NotNull(message = "Buy-in is required")
        @DecimalMin(value = "0.0", inclusive = true)
        BigDecimal buyIn,

        @Min(value = 1, message = "Entries must be at least 1")
        @Builder.Default
        Integer entries,

        @NotNull(message = "Tournament type is required")
        TournamentType tournamentType,

        @Min(value = 1)
        Integer resultPosition,

        @DecimalMin(value = "0.0", inclusive = true)
        BigDecimal prizeWon,

        String notes
    ) {
        public CreateRequest {
            if (entries == null) entries = 1;
            if (prizeWon == null) prizeWon = BigDecimal.ZERO;
            if (tournamentType == null) tournamentType = TournamentType.MTT;
        }
    }

    public record UpdateRequest(
        LocalDate playedAt,
        String name,
        String platform,
        @DecimalMin("0.0") BigDecimal buyIn,
        @Min(1) Integer entries,
        TournamentType tournamentType,
        @Min(1) Integer resultPosition,
        @DecimalMin("0.0") BigDecimal prizeWon,
        String notes
    ) {}

    public record Response(
        UUID id,
        LocalDate playedAt,
        String name,
        String platform,
        BigDecimal buyIn,
        Integer entries,
        TournamentType tournamentType,
        Integer resultPosition,
        BigDecimal prizeWon,
        BigDecimal totalInvested,
        BigDecimal netResult,
        boolean itm,
        String notes,
        Instant createdAt
    ) {}

    public record PagedResponse(
        java.util.List<Response> content,
        int page,
        int size,
        long totalElements,
        int totalPages
    ) {}
}
