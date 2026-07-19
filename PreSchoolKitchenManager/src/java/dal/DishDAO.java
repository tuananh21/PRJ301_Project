package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Dish;

public class DishDAO extends DBContext {
    
    public List<Dish> getAllDishes() {
        List<Dish> list = new ArrayList<>();
        String sql = "SELECT * FROM Dishes ORDER BY dishName ASC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                Dish d = new Dish();
                d.setDishID(rs.getInt("dishID"));
                d.setDishName(rs.getString("dishName"));
                d.setDescription(rs.getString("description"));
                list.add(d);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
    
    public Dish getDishByID(int dishID) {
        String sql = "SELECT * FROM Dishes WHERE dishID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, dishID);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                Dish d = new Dish();
                d.setDishID(rs.getInt("dishID"));
                d.setDishName(rs.getString("dishName"));
                d.setDescription(rs.getString("description"));
                return d;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    public boolean addDish(Dish dish) {
        String sql = "INSERT INTO Dishes (dishName, description) VALUES (?, ?)";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, dish.getDishName());
            st.setString(2, dish.getDescription());
            int row = st.executeUpdate();
            return row > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    public boolean updateDish(Dish dish) {
        String sql = "UPDATE Dishes SET dishName = ?, description = ? WHERE dishID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, dish.getDishName());
            st.setString(2, dish.getDescription());
            st.setInt(3, dish.getDishID());
            int row = st.executeUpdate();
            return row > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    public boolean deleteDish(int dishID) {
        String sql = "DELETE FROM Dishes WHERE dishID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, dishID);
            int row = st.executeUpdate();
            return row > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
