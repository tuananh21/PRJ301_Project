package dal;

import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.AgeGroup;
import model.Dish;
import model.Meal;
import model.MenuDetail;
import model.WeeklyMenu;

public class MenuDAO extends DBContext {

    public List<AgeGroup> getAllAgeGroups() {
        List<AgeGroup> list = new ArrayList<>();
        String sql = "SELECT * FROM AgeGroups ORDER BY groupID ASC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                AgeGroup ag = new AgeGroup();
                ag.setGroupID(rs.getInt("groupID"));
                ag.setGroupName(rs.getString("groupName"));
                ag.setDescription(rs.getString("description"));
                list.add(ag);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public AgeGroup getAgeGroupByID(int groupID) {
        String sql = "SELECT * FROM AgeGroups WHERE groupID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, groupID);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                AgeGroup ag = new AgeGroup();
                ag.setGroupID(rs.getInt("groupID"));
                ag.setGroupName(rs.getString("groupName"));
                ag.setDescription(rs.getString("description"));
                return ag;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Meal> getAllMeals() {
        List<Meal> list = new ArrayList<>();
        String sql = "SELECT * FROM Meals ORDER BY mealTime ASC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                Meal m = new Meal();
                m.setMealID(rs.getInt("mealID"));
                m.setMealName(rs.getString("mealName"));
                m.setMealTime(rs.getString("mealTime"));
                list.add(m);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public WeeklyMenu getWeeklyMenu(Date weekStartDate, int groupID) {
        String sql = "SELECT * FROM WeeklyMenus WHERE weekStartDate = ? AND groupID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setDate(1, weekStartDate);
            st.setInt(2, groupID);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                WeeklyMenu menu = new WeeklyMenu();
                menu.setMenuID(rs.getInt("menuID"));
                menu.setWeekStartDate(rs.getDate("weekStartDate"));
                menu.setGroupID(rs.getInt("groupID"));
                menu.setDescription(rs.getString("description"));
                menu.setAgeGroup(getAgeGroupByID(groupID));
                return menu;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public WeeklyMenu getWeeklyMenuByID(int menuID) {
        String sql = "SELECT * FROM WeeklyMenus WHERE menuID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, menuID);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                WeeklyMenu menu = new WeeklyMenu();
                menu.setMenuID(rs.getInt("menuID"));
                menu.setWeekStartDate(rs.getDate("weekStartDate"));
                menu.setGroupID(rs.getInt("groupID"));
                menu.setDescription(rs.getString("description"));
                menu.setAgeGroup(getAgeGroupByID(menu.getGroupID()));
                return menu;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<MenuDetail> getMenuDetails(int menuID) {
        List<MenuDetail> list = new ArrayList<>();
        String sql = "SELECT md.detailID, md.menuID, md.dayOfWeek, md.mealID, md.dishID, " +
                     "m.mealName, m.mealTime, d.dishName, d.description AS dishDesc " +
                     "FROM MenuDetails md " +
                     "JOIN Meals m ON md.mealID = m.mealID " +
                     "JOIN Dishes d ON md.dishID = d.dishID " +
                     "WHERE md.menuID = ? " +
                     "ORDER BY md.dayOfWeek ASC, m.mealTime ASC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, menuID);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                MenuDetail detail = new MenuDetail();
                detail.setDetailID(rs.getInt("detailID"));
                detail.setMenuID(rs.getInt("menuID"));
                detail.setDayOfWeek(rs.getInt("dayOfWeek"));
                detail.setMealID(rs.getInt("mealID"));
                detail.setDishID(rs.getInt("dishID"));
                
                Meal m = new Meal(rs.getInt("mealID"), rs.getString("mealName"), rs.getString("mealTime"));
                detail.setMeal(m);
                
                Dish d = new Dish(rs.getInt("dishID"), rs.getString("dishName"), rs.getString("dishDesc"));
                detail.setDish(d);
                
                list.add(detail);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public int getOrCreateWeeklyMenu(Date weekStartDate, int groupID, String description) {
        WeeklyMenu existing = getWeeklyMenu(weekStartDate, groupID);
        if (existing != null) {
            return existing.getMenuID();
        }

        String sql = "INSERT INTO WeeklyMenus (weekStartDate, groupID, description) VALUES (?, ?, ?)";
        try {
            PreparedStatement st = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            st.setDate(1, weekStartDate);
            st.setInt(2, groupID);
            st.setString(3, description);
            st.executeUpdate();
            ResultSet rs = st.getGeneratedKeys();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    public boolean saveMenuDetails(int menuID, List<MenuDetail> details) {
        try {
            connection.setAutoCommit(false); // Begin Transaction
            
            // Delete old details
            String deleteSql = "DELETE FROM MenuDetails WHERE menuID = ?";
            PreparedStatement deleteSt = connection.prepareStatement(deleteSql);
            deleteSt.setInt(1, menuID);
            deleteSt.executeUpdate();
            
            // Insert new details
            if (details != null && !details.isEmpty()) {
                String insertSql = "INSERT INTO MenuDetails (menuID, dayOfWeek, mealID, dishID) VALUES (?, ?, ?, ?)";
                PreparedStatement insertSt = connection.prepareStatement(insertSql);
                for (MenuDetail detail : details) {
                    insertSt.setInt(1, menuID);
                    insertSt.setInt(2, detail.getDayOfWeek());
                    insertSt.setInt(3, detail.getMealID());
                    insertSt.setInt(4, detail.getDishID());
                    insertSt.addBatch();
                }
                insertSt.executeBatch();
            }
            
            connection.commit(); // Commit Transaction
            connection.setAutoCommit(true);
            return true;
        } catch (SQLException e) {
            try {
                connection.rollback(); // Rollback on error
                connection.setAutoCommit(true);
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
        }
        return false;
    }
}
