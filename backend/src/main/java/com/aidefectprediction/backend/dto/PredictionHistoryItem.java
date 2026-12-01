package com.aidefectprediction.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

import java.time.Instant;

public class PredictionHistoryItem {

    private Long id;

    @JsonProperty("predicted_defect")
    private boolean predictedDefect;

    @JsonProperty("probability_of_defect")
    private double probabilityOfDefect;

    @JsonProperty("model")
    private String model;

    @JsonProperty("created_at")
    private Instant createdAt;

    public PredictionHistoryItem() {
    }

    public PredictionHistoryItem(
            Long id,
            boolean predictedDefect,
            double probabilityOfDefect,
            String model,
            Instant createdAt) {
        this.id = id;
        this.predictedDefect = predictedDefect;
        this.probabilityOfDefect = probabilityOfDefect;
        this.model = model;
        this.createdAt = createdAt;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public boolean isPredictedDefect() {
        return predictedDefect;
    }

    public void setPredictedDefect(boolean predictedDefect) {
        this.predictedDefect = predictedDefect;
    }

    public double getProbabilityOfDefect() {
        return probabilityOfDefect;
    }

    public void setProbabilityOfDefect(double probabilityOfDefect) {
        this.probabilityOfDefect = probabilityOfDefect;
    }

    public String getModel() {
        return model;
    }

    public void setModel(String model) {
        this.model = model;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Instant createdAt) {
        this.createdAt = createdAt;
    }
}
