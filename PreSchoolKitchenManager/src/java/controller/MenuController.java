package controller;

import dal.MenuDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Date;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.AgeGroup;
import model.Meal;
import model.MenuDetail;
import model.WeeklyMenu;

@WebServlet(name = "MenuController", urlPatterns = {"/menu"})
public class MenuController extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        
        MenuDAO menuDAO = new MenuDAO();
        
        // 1. Get list of all age groups for selector
        List<AgeGroup> ageGroups = menuDAO.getAllAgeGroups();
        request.setAttribute("ageGroups", ageGroups);
        
        // 2. Determine selected age group
        String groupIdParam = request.getParameter("groupId");
        int selectedGroupId = 1; // Default
        if (groupIdParam != null) {
            try {
                selectedGroupId = Integer.parseInt(groupIdParam);
            } catch (NumberFormatException e) {
                // Ignore and use default
            }
        } else if (ageGroups != null && !ageGroups.isEmpty()) {
            selectedGroupId = ageGroups.get(0).getGroupID();
        }
        request.setAttribute("selectedGroupId", selectedGroupId);
        
        // 3. Determine Monday date of the week
        String weekParam = request.getParameter("week");
        LocalDate targetDate;
        if (weekParam != null && !weekParam.trim().isEmpty()) {
            targetDate = parseLocalDate(weekParam);
        } else {
            targetDate = LocalDate.now();
        }
        
        // Find Monday of the target week
        LocalDate monday = targetDate.with(DayOfWeek.MONDAY);
        Date sqlMonday = Date.valueOf(monday);
        
        request.setAttribute("selectedWeek", monday.toString());
        request.setAttribute("selectedWeekFormatted", monday.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy")));
        request.setAttribute("prevWeek", monday.minusWeeks(1).toString());
        request.setAttribute("nextWeek", monday.plusWeeks(1).toString());
        
        // 4. Load Meals
        List<Meal> meals = menuDAO.getAllMeals();
        request.setAttribute("meals", meals);
        
        // 5. Load Weekly Menu
        WeeklyMenu weeklyMenu = menuDAO.getWeeklyMenu(sqlMonday, selectedGroupId);
        
        // Structure: Map<dayOfWeek, Map<mealID, List<MenuDetail>>>
        Map<Integer, Map<Integer, List<MenuDetail>>> menuGrid = new HashMap<>();
        
        // Pre-fill grid structure for Monday (2) to Friday (6)
        for (int day = 2; day <= 6; day++) {
            Map<Integer, List<MenuDetail>> mealMap = new HashMap<>();
            for (Meal m : meals) {
                mealMap.put(m.getMealID(), new java.util.ArrayList<>());
            }
            menuGrid.put(day, mealMap);
        }
        
        if (weeklyMenu != null) {
            request.setAttribute("weeklyMenu", weeklyMenu);
            List<MenuDetail> details = menuDAO.getMenuDetails(weeklyMenu.getMenuID());
            for (MenuDetail d : details) {
                int day = d.getDayOfWeek();
                int mealId = d.getMealID();
                if (menuGrid.containsKey(day) && menuGrid.get(day).containsKey(mealId)) {
                    menuGrid.get(day).get(mealId).add(d);
                }
            }
        }
        
        request.setAttribute("menuGrid", menuGrid);
        
        // Forward to the viewing page
        request.getRequestDispatcher("menu-view.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
    private LocalDate parseLocalDate(String dateStr) {
        if (dateStr == null || dateStr.trim().isEmpty()) {
            return LocalDate.now();
        }
        try {
            java.time.format.DateTimeFormatter dtf = java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy");
            return LocalDate.parse(dateStr, dtf);
        } catch (Exception e) {
            try {
                return LocalDate.parse(dateStr);
            } catch (Exception ex) {
                return LocalDate.now();
            }
        }
    }
}
