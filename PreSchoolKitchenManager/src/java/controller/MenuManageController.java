package controller;

import dal.DishDAO;
import dal.MenuDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.AgeGroup;
import model.Dish;
import model.Meal;
import model.MenuDetail;
import model.User;
import model.WeeklyMenu;

@WebServlet(name = "MenuManageController", urlPatterns = {"/menu-manage"})
public class MenuManageController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        
        // Role check: Only Manager can manage menus
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("currentUser");
        if (user == null || (!user.getRole().equals("Manager") && !user.getRole().equals("Admin"))) {
            response.sendRedirect("login.jsp?error=AccessDenied");
            return;
        }

        MenuDAO menuDAO = new MenuDAO();
        DishDAO dishDAO = new DishDAO();

        // 1. Get List of all AgeGroups and Meals
        List<AgeGroup> ageGroups = menuDAO.getAllAgeGroups();
        List<Meal> meals = menuDAO.getAllMeals();
        List<Dish> allDishes = dishDAO.getAllDishes();

        request.setAttribute("ageGroups", ageGroups);
        request.setAttribute("meals", meals);
        request.setAttribute("allDishes", allDishes);

        // 2. Read parameters
        String groupIdParam = request.getParameter("groupId");
        int selectedGroupId = 1;
        if (groupIdParam != null) {
            try {
                selectedGroupId = Integer.parseInt(groupIdParam);
            } catch (NumberFormatException e) {}
        } else if (ageGroups != null && !ageGroups.isEmpty()) {
            selectedGroupId = ageGroups.get(0).getGroupID();
        }
        request.setAttribute("selectedGroupId", selectedGroupId);

        String weekParam = request.getParameter("week");
        LocalDate targetDate = LocalDate.now();
        if (weekParam != null && !weekParam.trim().isEmpty()) {
            targetDate = parseLocalDate(weekParam);
        }
        LocalDate monday = targetDate.with(DayOfWeek.MONDAY);
        Date sqlMonday = Date.valueOf(monday);

        request.setAttribute("selectedWeek", monday.toString());
        request.setAttribute("selectedWeekFormatted", monday.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy")));

        // 3. Load or initialize Weekly Menu
        WeeklyMenu weeklyMenu = menuDAO.getWeeklyMenu(sqlMonday, selectedGroupId);
        
        // Structure to store currently selected dish IDs for checkbox checks: Map<"day_meal_dishId", true>
        Map<String, Boolean> currentSelections = new HashMap<>();
        
        if (weeklyMenu != null) {
            request.setAttribute("weeklyMenu", weeklyMenu);
            List<MenuDetail> details = menuDAO.getMenuDetails(weeklyMenu.getMenuID());
            for (MenuDetail d : details) {
                String key = d.getDayOfWeek() + "_" + d.getMealID() + "_" + d.getDishID();
                currentSelections.put(key, true);
            }
        }
        
        request.setAttribute("currentSelections", currentSelections);
        request.getRequestDispatcher("menu-manage.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("currentUser");
        if (user == null || (!user.getRole().equals("Manager") && !user.getRole().equals("Admin"))) {
            response.sendRedirect("login.jsp?error=AccessDenied");
            return;
        }

        MenuDAO menuDAO = new MenuDAO();

        // 1. Parse params
        int groupId = Integer.parseInt(request.getParameter("groupId"));
        String weekStr = request.getParameter("weekStartDate");
        String desc = request.getParameter("description");
        
        LocalDate targetDate = parseLocalDate(weekStr);
        LocalDate monday = targetDate.with(DayOfWeek.MONDAY);
        Date sqlMonday = Date.valueOf(monday);

        // 2. Get or create menu ID
        int menuId = menuDAO.getOrCreateWeeklyMenu(sqlMonday, groupId, desc);
        
        if (menuId > 0) {
            List<Meal> meals = menuDAO.getAllMeals();
            List<MenuDetail> details = new ArrayList<>();
            
            // Loop day of week (2 to 6) and meal ids to gather choices
            for (int day = 2; day <= 6; day++) {
                for (Meal m : meals) {
                    String paramName = "dishes_" + day + "_" + m.getMealID();
                    String[] dishIds = request.getParameterValues(paramName);
                    if (dishIds != null) {
                        for (String dishIdStr : dishIds) {
                            try {
                                int dishId = Integer.parseInt(dishIdStr);
                                MenuDetail d = new MenuDetail();
                                d.setMenuID(menuId);
                                d.setDayOfWeek(day);
                                d.setMealID(m.getMealID());
                                d.setDishID(dishId);
                                details.add(d);
                            } catch (NumberFormatException e) {}
                        }
                    }
                }
            }
            
            boolean success = menuDAO.saveMenuDetails(menuId, details);
            if (success) {
                response.sendRedirect("menu?groupId=" + groupId + "&week=" + monday + "&msg=success");
            } else {
                response.sendRedirect("menu-manage?groupId=" + groupId + "&week=" + monday + "&msg=error");
            }
        } else {
            response.sendRedirect("menu-manage?groupId=" + groupId + "&week=" + monday + "&msg=error");
        }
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
