package com.pokermetrics.service;

import com.pokermetrics.dto.TournamentDTO;
import com.pokermetrics.entity.Tournament;
import com.pokermetrics.entity.User;
import com.pokermetrics.enums.TournamentType;
import com.pokermetrics.exception.NotFoundException;
import com.pokermetrics.repository.TournamentRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class TournamentService {

    private final TournamentRepository tournamentRepository;

    @Transactional
    public TournamentDTO.Response create(User user, TournamentDTO.CreateRequest request) {
        var tournament = Tournament.builder()
            .user(user)
            .playedAt(request.playedAt())
            .name(request.name())
            .platform(request.platform())
            .buyIn(request.buyIn())
            .entries(request.entries())
            .tournamentType(request.tournamentType())
            .resultPosition(request.resultPosition())
            .prizeWon(request.prizeWon())
            .notes(request.notes())
            .build();

        return toResponse(tournamentRepository.save(tournament));
    }

    @Transactional(readOnly = true)
    public TournamentDTO.PagedResponse findAll(
        UUID userId,
        LocalDate fromDate,
        LocalDate toDate,
        TournamentType type,
        String platform,
        int page,
        int size
    ) {
        var pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "playedAt", "createdAt"));
        var result   = tournamentRepository.findByFilters(userId, fromDate, toDate, type, platform, pageable);

        return new TournamentDTO.PagedResponse(
            result.getContent().stream().map(this::toResponse).toList(),
            result.getNumber(),
            result.getSize(),
            result.getTotalElements(),
            result.getTotalPages()
        );
    }

    @Transactional(readOnly = true)
    public TournamentDTO.Response findById(UUID userId, UUID tournamentId) {
        return tournamentRepository.findByIdAndUserId(tournamentId, userId)
            .map(this::toResponse)
            .orElseThrow(() -> NotFoundException.tournament(tournamentId));
    }

    @Transactional
    public TournamentDTO.Response update(UUID userId, UUID tournamentId, TournamentDTO.UpdateRequest request) {
        var tournament = tournamentRepository.findByIdAndUserId(tournamentId, userId)
            .orElseThrow(() -> NotFoundException.tournament(tournamentId));

        if (request.playedAt()       != null) tournament.setPlayedAt(request.playedAt());
        if (request.name()           != null) tournament.setName(request.name());
        if (request.platform()       != null) tournament.setPlatform(request.platform());
        if (request.buyIn()          != null) tournament.setBuyIn(request.buyIn());
        if (request.entries()        != null) tournament.setEntries(request.entries());
        if (request.tournamentType() != null) tournament.setTournamentType(request.tournamentType());
        if (request.resultPosition() != null) tournament.setResultPosition(request.resultPosition());
        if (request.prizeWon()       != null) tournament.setPrizeWon(request.prizeWon());
        if (request.notes()          != null) tournament.setNotes(request.notes());

        return toResponse(tournamentRepository.save(tournament));
    }

    @Transactional
    public void delete(UUID userId, UUID tournamentId) {
        var tournament = tournamentRepository.findByIdAndUserId(tournamentId, userId)
            .orElseThrow(() -> NotFoundException.tournament(tournamentId));
        tournamentRepository.delete(tournament);
    }

    private TournamentDTO.Response toResponse(Tournament t) {
        return new TournamentDTO.Response(
            t.getId(),
            t.getPlayedAt(),
            t.getName(),
            t.getPlatform(),
            t.getBuyIn(),
            t.getEntries(),
            t.getTournamentType(),
            t.getResultPosition(),
            t.getPrizeWon(),
            t.getTotalInvested(),
            t.getNetResult(),
            t.isItm(),
            t.getNotes(),
            t.getCreatedAt()
        );
    }
}
