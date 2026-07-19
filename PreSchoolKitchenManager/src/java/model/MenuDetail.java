package model;

public class MenuDetail {
    private int detailID;
    private int menuID;
    private int dayOfWeek; // 2: Mon, 3: Tue, 4: Wed, 5: Thu, 6: Fri
    private int mealID;
    private int dishID;
    
    private Meal meal; // Joined field
    private Dish dish; // Joined field

    public MenuDetail() {}

    public MenuDetail(int detailID, int menuID, int dayOfWeek, int mealID, int dishID) {
        this.detailID = detailID;
        this.menuID = menuID;
        this.dayOfWeek = dayOfWeek;
        this.mealID = mealID;
        this.dishID = dishID;
    }

    public int getDetailID() {
        return detailID;
    }

    public void setDetailID(int detailID) {
        this.detailID = detailID;
    }

    public int getMenuID() {
        return menuID;
    }

    public void setMenuID(int menuID) {
        this.menuID = menuID;
    }

    public int getDayOfWeek() {
        return dayOfWeek;
    }

    public void setDayOfWeek(int dayOfWeek) {
        this.dayOfWeek = dayOfWeek;
    }

    public int getMealID() {
        return mealID;
    }

    public void setMealID(int mealID) {
        this.mealID = mealID;
    }

    public int getDishID() {
        return dishID;
    }

    public void setDishID(int dishID) {
        this.dishID = dishID;
    }

    public Meal getMeal() {
        return meal;
    }

    public void setMeal(Meal meal) {
        this.meal = meal;
    }

    public Dish getDish() {
        return dish;
    }

    public void setDish(Dish dish) {
        this.dish = dish;
    }
}
