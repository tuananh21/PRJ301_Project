package model;

public class Meal {
    private int mealID;
    private String mealName;
    private String mealTime;

    public Meal() {}

    public Meal(int mealID, String mealName, String mealTime) {
        this.mealID = mealID;
        this.mealName = mealName;
        this.mealTime = mealTime;
    }

    public int getMealID() {
        return mealID;
    }

    public void setMealID(int mealID) {
        this.mealID = mealID;
    }

    public String getMealName() {
        return mealName;
    }

    public void setMealName(String mealName) {
        this.mealName = mealName;
    }

    public String getMealTime() {
        return mealTime;
    }

    public void setMealTime(String mealTime) {
        this.mealTime = mealTime;
    }
}
