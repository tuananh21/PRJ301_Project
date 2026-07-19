package dal;

import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.DailyConsumption;
import model.Dish;
import model.Ingredient;
import model.IngredientImport;
import model.Recipe;

public class IngredientDAO extends DBContext {

    public List<Ingredient> getAllIngredients() {
        List<Ingredient> list = new ArrayList<>();
        String sql = "SELECT * FROM Ingredients ORDER BY ingredientName ASC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(new Ingredient(
                    rs.getInt("ingredientID"),
                    rs.getString("ingredientName"),
                    rs.getString("unit"),
                    rs.getDouble("stockQty"),
                    rs.getDouble("pricePerUnit")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Ingredient getIngredientByID(int id) {
        String sql = "SELECT * FROM Ingredients WHERE ingredientID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return new Ingredient(
                    rs.getInt("ingredientID"),
                    rs.getString("ingredientName"),
                    rs.getString("unit"),
                    rs.getDouble("stockQty"),
                    rs.getDouble("pricePerUnit")
                );
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean addIngredient(Ingredient ing) {
        String sql = "INSERT INTO Ingredients (ingredientName, unit, stockQty, pricePerUnit) VALUES (?, ?, ?, ?)";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, ing.getIngredientName());
            st.setString(2, ing.getUnit());
            st.setDouble(3, ing.getStockQty());
            st.setDouble(4, ing.getPricePerUnit());
            return st.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateIngredient(Ingredient ing) {
        String sql = "UPDATE Ingredients SET ingredientName = ?, unit = ?, stockQty = ?, pricePerUnit = ? WHERE ingredientID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, ing.getIngredientName());
            st.setString(2, ing.getUnit());
            st.setDouble(3, ing.getStockQty());
            st.setDouble(4, ing.getPricePerUnit());
            st.setInt(5, ing.getIngredientID());
            return st.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deleteIngredient(int id) {
        String sql = "DELETE FROM Ingredients WHERE ingredientID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            return st.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // Recipe Operations
    public List<Recipe> getRecipesByDish(int dishID) {
        List<Recipe> list = new ArrayList<>();
        String sql = "SELECT r.*, d.dishName, i.ingredientName, i.unit, i.pricePerUnit FROM Recipes r " +
                     "JOIN Dishes d ON r.dishID = d.dishID " +
                     "JOIN Ingredients i ON r.ingredientID = i.ingredientID " +
                     "WHERE r.dishID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, dishID);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                Recipe r = new Recipe();
                r.setRecipeID(rs.getInt("recipeID"));
                r.setDishID(rs.getInt("dishID"));
                r.setIngredientID(rs.getInt("ingredientID"));
                r.setQtyPerServing(rs.getDouble("qtyPerServing"));
                
                Dish d = new Dish(rs.getInt("dishID"), rs.getString("dishName"), "");
                r.setDish(d);
                
                Ingredient ing = new Ingredient(rs.getInt("ingredientID"), rs.getString("ingredientName"), rs.getString("unit"), 0, rs.getDouble("pricePerUnit"));
                r.setIngredient(ing);
                
                list.add(r);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean saveRecipe(int dishID, List<Recipe> recipes) {
        try {
            connection.setAutoCommit(false);
            
            // Delete existing recipe elements
            String deleteSql = "DELETE FROM Recipes WHERE dishID = ?";
            PreparedStatement deleteSt = connection.prepareStatement(deleteSql);
            deleteSt.setInt(1, dishID);
            deleteSt.executeUpdate();
            
            // Insert new elements
            String insertSql = "INSERT INTO Recipes (dishID, ingredientID, qtyPerServing) VALUES (?, ?, ?)";
            PreparedStatement insertSt = connection.prepareStatement(insertSql);
            for (Recipe r : recipes) {
                insertSt.setInt(1, dishID);
                insertSt.setInt(2, r.getIngredientID());
                insertSt.setDouble(3, r.getQtyPerServing());
                insertSt.addBatch();
            }
            insertSt.executeBatch();
            
            connection.commit();
            connection.setAutoCommit(true);
            return true;
        } catch (SQLException e) {
            try {
                connection.rollback();
                connection.setAutoCommit(true);
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
        }
        return false;
    }

    // Ingredient Imports
    public List<IngredientImport> getAllImports() {
        List<IngredientImport> list = new ArrayList<>();
        String sql = "SELECT r.*, i.ingredientName, i.unit FROM IngredientImports r " +
                     "JOIN Ingredients i ON r.ingredientID = i.ingredientID " +
                     "ORDER BY r.importDate DESC, r.importID DESC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                IngredientImport imp = new IngredientImport();
                imp.setImportID(rs.getInt("importID"));
                imp.setIngredientID(rs.getInt("ingredientID"));
                imp.setImportDate(rs.getDate("importDate"));
                imp.setQuantity(rs.getDouble("quantity"));
                imp.setPrice(rs.getDouble("price"));
                
                Ingredient ing = new Ingredient(rs.getInt("ingredientID"), rs.getString("ingredientName"), rs.getString("unit"), 0, 0);
                imp.setIngredient(ing);
                
                list.add(imp);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean addImport(IngredientImport imp) {
        try {
            connection.setAutoCommit(false);
            
            // Insert import log
            String insertSql = "INSERT INTO IngredientImports (ingredientID, importDate, quantity, price) VALUES (?, ?, ?, ?)";
            PreparedStatement insertSt = connection.prepareStatement(insertSql);
            insertSt.setInt(1, imp.getIngredientID());
            insertSt.setDate(2, imp.getImportDate());
            insertSt.setDouble(3, imp.getQuantity());
            insertSt.setDouble(4, imp.getPrice());
            insertSt.executeUpdate();
            
            // Update stock quantity and price in catalog
            String updateSql = "UPDATE Ingredients SET stockQty = stockQty + ?, pricePerUnit = ? WHERE ingredientID = ?";
            PreparedStatement updateSt = connection.prepareStatement(updateSql);
            updateSt.setDouble(1, imp.getQuantity());
            updateSt.setDouble(2, imp.getPrice());
            updateSt.setInt(3, imp.getIngredientID());
            updateSt.executeUpdate();
            
            connection.commit();
            connection.setAutoCommit(true);
            return true;
        } catch (SQLException e) {
            try {
                connection.rollback();
                connection.setAutoCommit(true);
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
        }
        return false;
    }

    // Fetch Daily Consumption Log
    public List<DailyConsumption> getDailyConsumption(Date date) {
        List<DailyConsumption> list = new ArrayList<>();
        // Pre-fetch calculated estimate values
        Map<Integer, Double> estimates = getEstimatedIngredients(date);
        List<Ingredient> ingredients = getAllIngredients();
        
        String sql = "SELECT * FROM DailyConsumption WHERE date = ? AND ingredientID = ?";
        try {
            for (Ingredient i : ingredients) {
                PreparedStatement st = connection.prepareStatement(sql);
                st.setDate(1, date);
                st.setInt(2, i.getIngredientID());
                ResultSet rs = st.executeQuery();
                
                DailyConsumption dc = new DailyConsumption();
                dc.setDate(date);
                dc.setIngredientID(i.getIngredientID());
                dc.setIngredient(i);
                
                double estimated = estimates.getOrDefault(i.getIngredientID(), 0.0);
                dc.setEstimatedQty(estimated);
                
                if (rs.next()) {
                    dc.setConsumptionID(rs.getInt("consumptionID"));
                    dc.setActualQtyUsed(rs.getDouble("actualQtyUsed"));
                } else {
                    // Default actual usage to estimated quantity
                    dc.setActualQtyUsed(estimated);
                }
                list.add(dc);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean saveDailyConsumption(List<DailyConsumption> list, Date date) {
        try {
            connection.setAutoCommit(false);
            
            // Remove previous consumption logs for this date
            String deleteSql = "DELETE FROM DailyConsumption WHERE date = ?";
            PreparedStatement deleteSt = connection.prepareStatement(deleteSql);
            deleteSt.setDate(1, date);
            deleteSt.executeUpdate();
            
            // Insert new logs, and DEDUCT the stockQty from Ingredients
            String insertSql = "INSERT INTO DailyConsumption (date, ingredientID, estimatedQty, actualQtyUsed) VALUES (?, ?, ?, ?)";
            PreparedStatement insertSt = connection.prepareStatement(insertSql);
            
            String updateStockSql = "UPDATE Ingredients SET stockQty = stockQty - ? WHERE ingredientID = ?";
            PreparedStatement updateStockSt = connection.prepareStatement(updateStockSql);
            
            for (DailyConsumption dc : list) {
                // If actual consumption is 0 and estimate is 0, we can skip log to keep DB clean, but inserting is fine.
                insertSt.setDate(1, date);
                insertSt.setInt(2, dc.getIngredientID());
                insertSt.setDouble(3, dc.getEstimatedQty());
                insertSt.setDouble(4, dc.getActualQtyUsed());
                insertSt.addBatch();
                
                // Deduct only when there is actual usage
                if (dc.getActualQtyUsed() > 0) {
                    updateStockSt.setDouble(1, dc.getActualQtyUsed());
                    updateStockSt.setInt(2, dc.getIngredientID());
                    updateStockSt.addBatch();
                }
            }
            insertSt.executeBatch();
            updateStockSt.executeBatch();
            
            connection.commit();
            connection.setAutoCommit(true);
            return true;
        } catch (SQLException e) {
            try {
                connection.rollback();
                connection.setAutoCommit(true);
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
        }
        return false;
    }

    // Business Logic: Compute estimated ingredients required for a date based on portion counts and menus
    public Map<Integer, Double> getEstimatedIngredients(Date date) {
        Map<Integer, Double> map = new HashMap<>();
        
        LocalDate localDate = date.toLocalDate();
        int dayOfWeek = localDate.getDayOfWeek().getValue() + 1; // Mon -> 2, Fri -> 6. Sunday is 8, Sat is 7
        if (dayOfWeek < 2 || dayOfWeek > 6) {
            // Weekend: no meals cooked
            return map;
        }
        
        // Find Monday of the week
        LocalDate monday = localDate.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        Date weekStart = Date.valueOf(monday);
        
        // Fetch active portions count per age group
        AttendanceDAO attendanceDAO = new AttendanceDAO();
        List<Map<String, Object>> portionCounts = attendanceDAO.getPortionCounts(date);
        
        // Age group present portions sum
        int nurseryPortions = 0;
        int kindergartenPortions = 0;
        for (Map<String, Object> p : portionCounts) {
            int gId = (int) p.get("groupID");
            int cook = (int) p.get("portionsToCook");
            if (gId == 1) {
                nurseryPortions += cook;
            } else if (gId == 2) {
                kindergartenPortions += cook;
            }
        }
        
        // Query dishes scheduled for this day
        String sql = "SELECT md.dishID, wm.groupID FROM MenuDetails md " +
                     "JOIN WeeklyMenus wm ON md.menuID = wm.menuID " +
                     "WHERE wm.weekStartDate = ? AND md.dayOfWeek = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setDate(1, weekStart);
            st.setInt(2, dayOfWeek);
            ResultSet rs = st.executeQuery();
            
            while (rs.next()) {
                int dishID = rs.getInt("dishID");
                int groupID = rs.getInt("groupID");
                int portions = (groupID == 1) ? nurseryPortions : kindergartenPortions;
                
                if (portions <= 0) continue;
                
                // Fetch recipe for this dish
                List<Recipe> recipes = getRecipesByDish(dishID);
                for (Recipe r : recipes) {
                    double needed = r.getQtyPerServing() * portions;
                    map.put(r.getIngredientID(), map.getOrDefault(r.getIngredientID(), 0.0) + needed);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }
}
