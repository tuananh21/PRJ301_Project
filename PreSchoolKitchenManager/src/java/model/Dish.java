package model;

public class Dish {
    private int dishID;
    private String dishName;
    private String description;

    public Dish() {}

    public Dish(int dishID, String dishName, String description) {
        this.dishID = dishID;
        this.dishName = dishName;
        this.description = description;
    }

    public int getDishID() {
        return dishID;
    }

    public void setDishID(int dishID) {
        this.dishID = dishID;
    }

    public String getDishName() {
        return dishName;
    }

    public void setDishName(String dishName) {
        this.dishName = dishName;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }
}
