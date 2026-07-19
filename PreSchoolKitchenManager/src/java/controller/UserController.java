package controller;

import dal.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import model.User;

@WebServlet(name = "UserController", urlPatterns = {"/users"})
public class UserController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");
        if (currentUser == null || !currentUser.getRole().equals("Admin")) {
            response.sendRedirect(request.getContextPath() + "/auth?action=login");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        UserDAO userDAO = new UserDAO();

        if ("list".equals(action)) {
            List<User> users = userDAO.getAllUsers();
            request.setAttribute("users", users);
            request.getRequestDispatcher("/users-admin.jsp").forward(request, response);
        } else if ("delete".equals(action)) {
            int id = Integer.parseInt(request.getParameter("userID"));
            // Prevent self-deletion
            if (id == currentUser.getUserID()) {
                session.setAttribute("toastMsg", "Không thể tự xóa tài khoản của chính mình!");
            } else {
                boolean ok = userDAO.deleteUser(id);
                if (ok) {
                    session.setAttribute("toastMsg", "Đã xóa người dùng thành công!");
                } else {
                    session.setAttribute("toastMsg", "Lỗi xóa người dùng!");
                }
            }
            response.sendRedirect(request.getContextPath() + "/users?action=list");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");
        if (currentUser == null || !currentUser.getRole().equals("Admin")) {
            response.sendRedirect(request.getContextPath() + "/auth?action=login");
            return;
        }

        String action = request.getParameter("action");
        UserDAO userDAO = new UserDAO();

        if ("add".equals(action)) {
            String uName = request.getParameter("username");
            String pass = request.getParameter("password");
            String fullName = request.getParameter("fullName");
            String role = request.getParameter("role");
            
            User u = new User();
            u.setUsername(uName);
            u.setPassword(pass);
            u.setFullName(fullName);
            u.setRole(role);
            
            boolean ok = userDAO.addUser(u);
            if (ok) {
                session.setAttribute("toastMsg", "Đã tạo tài khoản " + uName + " thành công!");
            } else {
                session.setAttribute("toastMsg", "Tên đăng nhập đã tồn tại!");
            }
            response.sendRedirect(request.getContextPath() + "/users?action=list");
            
        } else if ("update".equals(action)) {
            int id = Integer.parseInt(request.getParameter("userID"));
            String pass = request.getParameter("password");
            String fullName = request.getParameter("fullName");
            String role = request.getParameter("role");
            
            User u = userDAO.getUserByID(id);
            if (u != null) {
                u.setPassword(pass);
                u.setFullName(fullName);
                u.setRole(role);
                
                boolean ok = userDAO.updateUser(u);
                if (ok) {
                    session.setAttribute("toastMsg", "Đã cập nhật tài khoản " + u.getUsername() + "!");
                } else {
                    session.setAttribute("toastMsg", "Lỗi cập nhật tài khoản!");
                }
            }
            response.sendRedirect(request.getContextPath() + "/users?action=list");
        }
    }
}
