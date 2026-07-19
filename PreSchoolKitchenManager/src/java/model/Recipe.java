package model;

public class Recipe {
    private int recipeID;
    private int dishID;
    private int ingredientID;
    private double qtyPerServing;
    
    private Dish dish; // Joined field
    private Ingredient ingredient; // Joined field

    public Recipe() {}

    public int getRecipeID() {
        return recipeID;
    }

    public void setRecipeID(int recipeID) {
        this.recipeID = recipeID;
    }

    public int getDishID() {
        return dishID;
    }

    public void setDishID(int dishID) {
        this.dishID = dishID;
    }

    public int getIngredientID() {
        return ingredientID;
    }

    public void setIngredientID(int ingredientID) {
        this.ingredientID = ingredientID;
    }

    public double getQtyPerServing() {
        return qtyPerServing;
    }

    public void setQtyPerServing(double qtyPerServing) {
        this.qtyPerServing = qtyPerServing;
    }

    public Dish getDish() {
        return dish;
    }

    public void setDish(Dish dish) {
        this.dish = dish;
    }

    public Ingredient getIngredient() {
        return ingredient;
    }

    public void setIngredient(Ingredient ingredient) {
        this.ingredient = ingredient;
    }
}
