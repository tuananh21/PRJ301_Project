package model;

import java.sql.Date;

public class DailyConsumption {
    private int consumptionID;
    private Date date;
    private int ingredientID;
    private double estimatedQty;
    private double actualQtyUsed;
    
    private Ingredient ingredient; // Joined field

    public DailyConsumption() {}

    public int getConsumptionID() {
        return consumptionID;
    }

    public void setConsumptionID(int consumptionID) {
        this.consumptionID = consumptionID;
    }

    public Date getDate() {
        return date;
    }

    public void setDate(Date date) {
        this.date = date;
    }

    public int getIngredientID() {
        return ingredientID;
    }

    public void setIngredientID(int ingredientID) {
        this.ingredientID = ingredientID;
    }

    public double getEstimatedQty() {
        return estimatedQty;
    }

    public void setEstimatedQty(double estimatedQty) {
        this.estimatedQty = estimatedQty;
    }

    public double getActualQtyUsed() {
        return actualQtyUsed;
    }

    public void setActualQtyUsed(double actualQtyUsed) {
        this.actualQtyUsed = actualQtyUsed;
    }

    public Ingredient getIngredient() {
        return ingredient;
    }

    public void setIngredient(Ingredient ingredient) {
        this.ingredient = ingredient;
    }
}
