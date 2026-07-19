package controller;

import dal.DishDAO;
import dal.IngredientDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import model.DailyConsumption;
import model.Dish;
import model.Ingredient;
import model.IngredientImport;
import model.Recipe;
import model.User;
import utils.DateUtils;

@WebServlet(name = "IngredientController", urlPatterns = {"/ingredients"})
public class IngredientController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("currentUser");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/auth?action=login");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        IngredientDAO ingDAO = new IngredientDAO();

        if ("list".equals(action)) {
            if (user.getRole().equals("Manager") || user.getRole().equals("Admin")) {
                // Manager / Admin: sees full inventory lists & imports
                List<Ingredient> ingredients = ingDAO.getAllIngredients();
                List<IngredientImport> imports = ingDAO.getAllImports();
                
                request.setAttribute("ingredients", ingredients);
                request.setAttribute("imports", imports);
                request.getRequestDispatcher("/ingredients.jsp").forward(request, response);
                
            } else if (user.getRole().equals("KitchenStaff")) {
                // Kitchen staff: sees daily consumption calculator
                String dateStr = request.getParameter("date");
                Date date;
                if (dateStr == null || dateStr.trim().isEmpty()) {
                    date = new Date(System.currentTimeMillis());
                } else {
                    date = DateUtils.parseDate(dateStr);
                }
                
                List<DailyConsumption> consumptionList = ingDAO.getDailyConsumption(date);
                request.setAttribute("date", date);
                request.setAttribute("consumptionList", consumptionList);
                request.getRequestDispatcher("/consumption.jsp").forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/menu");
            }
            
        } else if ("recipe".equals(action)) {
            if (user.getRole().equals("Manager") || user.getRole().equals("Admin")) {
                DishDAO dishDAO = new DishDAO();
                List<Dish> dishes = dishDAO.getAllDishes();
                request.setAttribute("dishes", dishes);
                
                String dishIdStr = request.getParameter("dishID");
                int dishID;
                if (dishIdStr == null || dishIdStr.isEmpty()) {
                    dishID = dishes.isEmpty() ? 0 : dishes.get(0).getDishID();
                } else {
                    dishID = Integer.parseInt(dishIdStr);
                }
                
                request.setAttribute("selectedDishID", dishID);
                if (dishID > 0) {
                    List<Recipe> recipe = ingDAO.getRecipesByDish(dishID);
                    // Map recipes by ingredientID for easy checking in JSP
                    Map<Integer, Recipe> recipeMap = new java.util.HashMap<>();
                    for (Recipe r : recipe) {
                        recipeMap.put(r.getIngredientID(), r);
                    }
                    request.setAttribute("recipeMap", recipeMap);
                }
                
                List<Ingredient> ingredients = ingDAO.getAllIngredients();
                request.setAttribute("ingredients", ingredients);
                
                request.getRequestDispatcher("/recipes.jsp").forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/menu");
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("currentUser");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/auth?action=login");
            return;
        }

        String action = request.getParameter("action");
        IngredientDAO ingDAO = new IngredientDAO();

        if ("add".equals(action)) {
            // Manager adds new ingredient type
            String name = request.getParameter("ingredientName");
            String unit = request.getParameter("unit");
            double stock = Double.parseDouble(request.getParameter("stockQty"));
            double price = Double.parseDouble(request.getParameter("pricePerUnit"));
            
            Ingredient ing = new Ingredient(0, name, unit, stock, price);
            boolean ok = ingDAO.addIngredient(ing);
            if (ok) {
                session.setAttribute("toastMsg", "Đã thêm nguyên liệu " + name + "!");
            } else {
                session.setAttribute("toastMsg", "Lỗi thêm nguyên liệu (Tên nguyên liệu có thể đã trùng)!");
            }
            response.sendRedirect(request.getContextPath() + "/ingredients?action=list");
            
        } else if ("import".equals(action)) {
            // Manager records import log
            int ingID = Integer.parseInt(request.getParameter("ingredientID"));
            Date date = DateUtils.parseDate(request.getParameter("importDate"));
            double qty = Double.parseDouble(request.getParameter("quantity"));
            double price = Double.parseDouble(request.getParameter("price"));
            
            IngredientImport imp = new IngredientImport();
            imp.setIngredientID(ingID);
            imp.setImportDate(date);
            imp.setQuantity(qty);
            imp.setPrice(price);
            
            boolean ok = ingDAO.addImport(imp);
            if (ok) {
                session.setAttribute("toastMsg", "Đã nhập thêm kho nguyên liệu!");
            } else {
                session.setAttribute("toastMsg", "Lỗi nhập kho!");
            }
            response.sendRedirect(request.getContextPath() + "/ingredients?action=list");
            
        } else if ("recipe-save".equals(action)) {
            // Manager saves recipe for a dish
            int dishID = Integer.parseInt(request.getParameter("dishID"));
            List<Ingredient> ingredients = ingDAO.getAllIngredients();
            List<Recipe> list = new ArrayList<>();
            
            for (Ingredient i : ingredients) {
                String qtyStr = request.getParameter("qty_" + i.getIngredientID());
                if (qtyStr != null && !qtyStr.trim().isEmpty()) {
                    try {
                        double qty = Double.parseDouble(qtyStr);
                        if (qty > 0) {
                            Recipe r = new Recipe();
                            r.setDishID(dishID);
                            r.setIngredientID(i.getIngredientID());
                            r.setQtyPerServing(qty);
                            list.add(r);
                        }
                    } catch (NumberFormatException e) {
                        // ignore empty or invalid format
                    }
                }
            }
            
            boolean ok = ingDAO.saveRecipe(dishID, list);
            if (ok) {
                session.setAttribute("toastMsg", "Đã lưu công thức món ăn thành công!");
            } else {
                session.setAttribute("toastMsg", "Lỗi lưu công thức!");
            }
            response.sendRedirect(request.getContextPath() + "/ingredients?action=recipe&dishID=" + dishID);
            
        } else if ("consumption-save".equals(action)) {
            // Kitchen staff saves actual consumption
            Date date = DateUtils.parseDate(request.getParameter("date"));
            List<Ingredient> ingredients = ingDAO.getAllIngredients();
            List<DailyConsumption> list = new ArrayList<>();
            
            for (Ingredient i : ingredients) {
                String estStr = request.getParameter("est_" + i.getIngredientID());
                String actStr = request.getParameter("act_" + i.getIngredientID());
                
                double est = 0;
                double act = 0;
                
                if (estStr != null && !estStr.trim().isEmpty()) {
                    est = Double.parseDouble(estStr);
                }
                if (actStr != null && !actStr.trim().isEmpty()) {
                    act = Double.parseDouble(actStr);
                }
                
                // Save if estimate > 0 or actual > 0
                if (est > 0 || act > 0) {
                    DailyConsumption dc = new DailyConsumption();
                    dc.setDate(date);
                    dc.setIngredientID(i.getIngredientID());
                    dc.setEstimatedQty(est);
                    dc.setActualQtyUsed(act);
                    list.add(dc);
                }
            }
            
            boolean ok = ingDAO.saveDailyConsumption(list, date);
            if (ok) {
                session.setAttribute("toastMsg", "Đã lưu và cập nhật trừ kho nguyên liệu thành công!");
            } else {
                session.setAttribute("toastMsg", "Lỗi lưu lượng tiêu thụ!");
            }
            response.sendRedirect(request.getContextPath() + "/ingredients?action=list&date=" + date);
        }
    }
}
