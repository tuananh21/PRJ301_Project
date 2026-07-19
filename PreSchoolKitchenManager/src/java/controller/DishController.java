package controller;

import dal.DishDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import model.Dish;
import model.User;

@WebServlet(name = "DishController", urlPatterns = {"/dishes"})
public class DishController extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        
        // Authorization: Admin or Manager can manage dishes
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("currentUser");
        if (user == null || (!user.getRole().equals("Manager") && !user.getRole().equals("Admin"))) {
            response.sendRedirect("login.jsp?error=AccessDenied");
            return;
        }

        DishDAO dishDAO = new DishDAO();
        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        try {
            switch (action) {
                case "list":
                    List<Dish> list = dishDAO.getAllDishes();
                    request.setAttribute("dishes", list);
                    request.getRequestDispatcher("dishes.jsp").forward(request, response);
                    break;
                    
                case "add":
                    String addName = request.getParameter("dishName");
                    String addDesc = request.getParameter("description");
                    if (addName != null && !addName.trim().isEmpty()) {
                        Dish d = new Dish();
                        d.setDishName(addName.trim());
                        d.setDescription(addDesc != null ? addDesc.trim() : "");
                        dishDAO.addDish(d);
                    }
                    response.sendRedirect("dishes");
                    break;
                    
                case "update":
                    int updateId = Integer.parseInt(request.getParameter("dishID"));
                    String updateName = request.getParameter("dishName");
                    String updateDesc = request.getParameter("description");
                    if (updateName != null && !updateName.trim().isEmpty()) {
                        Dish d = new Dish(updateId, updateName.trim(), updateDesc != null ? updateDesc.trim() : "");
                        dishDAO.updateDish(d);
                    }
                    response.sendRedirect("dishes");
                    break;
                    
                case "delete":
                    int deleteId = Integer.parseInt(request.getParameter("dishID"));
                    dishDAO.deleteDish(deleteId);
                    response.sendRedirect("dishes");
                    break;
                    
                default:
                    response.sendRedirect("dishes");
                    break;
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("dishes?error=SystemError");
        }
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
}
