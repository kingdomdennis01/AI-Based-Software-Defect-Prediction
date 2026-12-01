package com.aidefectprediction.backend.service;

import com.aidefectprediction.backend.client.MlServiceClient;
import com.aidefectprediction.backend.dto.PredictionHistoryItem;
import com.aidefectprediction.backend.dto.PredictionRequest;
import com.aidefectprediction.backend.dto.PredictionResponse;
import com.aidefectprediction.backend.entity.AppUser;
import com.aidefectprediction.backend.entity.PredictionRecord;
import com.aidefectprediction.backend.repository.AppUserRepository;
import com.aidefectprediction.backend.repository.PredictionRecordRepository;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class PredictionService {

    private final MlServiceClient mlServiceClient;
    private final AppUserRepository appUserRepository;
    private final PredictionRecordRepository predictionRecordRepository;
    private final ObjectMapper objectMapper;

    @Autowired
    public PredictionService(
            MlServiceClient mlServiceClient,
            AppUserRepository appUserRepository,
            PredictionRecordRepository predictionRecordRepository,
            ObjectMapper objectMapper) {
        this.mlServiceClient = mlServiceClient;
        this.appUserRepository = appUserRepository;
        this.predictionRecordRepository = predictionRecordRepository;
        this.objectMapper = objectMapper;
    }

    public PredictionService(MlServiceClient mlServiceClient) {
        this(mlServiceClient, null, null, new ObjectMapper());
    }

    public PredictionResponse predict(PredictionRequest request) {
        PredictionResponse response = mlServiceClient.predict(request);
        persistIfAuthenticated(request, response);
        return response;
    }

    @Transactional(readOnly = true)
    public List<PredictionHistoryItem> historyForCurrentUser() {
        if (predictionRecordRepository == null || appUserRepository == null) {
            return List.of();
        }

        AppUser user = currentUser();
        if (user == null) {
            return List.of();
        }

        return predictionRecordRepository
                .findByUser_IdOrderByCreatedAtDesc(user.getId())
                .stream()
                .map(record -> new PredictionHistoryItem(
                        record.getId(),
                        record.isPredictedDefect(),
                        record.getDefectProbability(),
                        record.getModelName(),
                        record.getCreatedAt()
                ))
                .toList();
    }

    private void persistIfAuthenticated(
            PredictionRequest request,
            PredictionResponse response) {

        if (predictionRecordRepository == null || appUserRepository == null) {
            return;
        }

        AppUser user = currentUser();
        if (user == null) {
            return;
        }

        PredictionRecord record = new PredictionRecord();
        record.setUser(user);
        record.setPredictedDefect(response.isPredictedDefect());
        record.setDefectProbability(response.getProbabilityOfDefect());
        record.setModelName(response.getModel());

        try {
            record.setInputFeaturesJson(
                    objectMapper.writeValueAsString(request.getFeatures())
            );
        } catch (JsonProcessingException exception) {
            record.setInputFeaturesJson("{}");
        }

        predictionRecordRepository.save(record);
    }

    private AppUser currentUser() {
        Authentication authentication =
                SecurityContextHolder.getContext().getAuthentication();

        if (authentication == null
                || !authentication.isAuthenticated()
                || "anonymousUser".equals(authentication.getName())) {
            return null;
        }

        return appUserRepository
                .findByEmail(authentication.getName())
                .orElse(null);
    }
}
