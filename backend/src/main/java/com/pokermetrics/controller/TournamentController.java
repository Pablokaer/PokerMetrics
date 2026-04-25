package com.pokermetrics.controller;

import com.pokermetrics.dto.ApiResponse;
import com.pokermetrics.dto.TournamentDTO;
import com.pokermetrics.entity.User;
import com.pokermetrics.enums.TournamentType;
import com.pokermetrics.service.TournamentService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.UUID;

@RestController
@RequestMapping("/tournaments")
@RequiredArgsConstructor
public class TournamentController {

    private final TournamentService tournamentService;

    @PostMapping
    public ResponseEntity<ApiResponse<TournamentDTO.Response>> create(
        @AuthenticationPrincipal User user,
        @Valid @RequestBody TournamentDTO.CreateRequest request
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
            .body(ApiResponse.ok(tournamentService.create(user, request), "Tournament added"));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<TournamentDTO.PagedResponse>> getAll(
        @AuthenticationPrincipal User user,
        @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
        @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to,
        @RequestParam(required = false) TournamentType type,
        @RequestParam(required = false) String platform,
        @RequestParam(defaultValue = "0")  int page,
        @RequestParam(defaultValue = "20") int size
    ) {
        return ResponseEntity.ok(ApiResponse.ok(
            tournamentService.findAll(user.getId(), from, to, type, platform, page, size)
        ));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<TournamentDTO.Response>> getOne(
        @AuthenticationPrincipal User user,
        @PathVariable UUID id
    ) {
        return ResponseEntity.ok(ApiResponse.ok(tournamentService.findById(user.getId(), id)));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<TournamentDTO.Response>> update(
        @AuthenticationPrincipal User user,
        @PathVariable UUID id,
        @Valid @RequestBody TournamentDTO.UpdateRequest request
    ) {
        return ResponseEntity.ok(ApiResponse.ok(tournamentService.update(user.getId(), id, request)));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> delete(
        @AuthenticationPrincipal User user,
        @PathVariable UUID id
    ) {
        tournamentService.delete(user.getId(), id);
        return ResponseEntity.ok(ApiResponse.ok(null, "Tournament deleted"));
    }
}
