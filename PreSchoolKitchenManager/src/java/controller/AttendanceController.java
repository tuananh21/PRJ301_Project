package controller;

import dal.AttendanceDAO;
import dal.StudentDAO;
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
import model.Attendance;
import model.Clazz;
import model.Student;
import model.User;
import utils.DateUtils;

@WebServlet(name = "AttendanceController", urlPatterns = {"/attendance"})
public class AttendanceController extends HttpServlet {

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
            action = "view";
        }

        AttendanceDAO attDAO = new AttendanceDAO();
        StudentDAO studentDAO = new StudentDAO();

        if (action.equals("view")) {
            String dateStr = request.getParameter("date");
            Date date;
            if (dateStr == null || dateStr.trim().isEmpty()) {
                date = new Date(System.currentTimeMillis());
            } else {
                date = DateUtils.parseDate(dateStr);
            }
            request.setAttribute("date", date);

            if (user.getRole().equals("Teacher")) {
                // Teacher: gets all classes or default class
                List<Clazz> classes = studentDAO.getAllClasses();
                request.setAttribute("classes", classes);
                
                String classIdStr = request.getParameter("classID");
                int classID;
                if (classIdStr == null || classIdStr.isEmpty()) {
                    classID = classes.isEmpty() ? 0 : classes.get(0).getClassID();
                } else {
                    classID = Integer.parseInt(classIdStr);
                }
                
                List<Attendance> attendanceList = attDAO.getAttendanceByClassAndDate(classID, date);
                request.setAttribute("selectedClassID", classID);
                request.setAttribute("attendanceList", attendanceList);
                request.getRequestDispatcher("/attendance-teacher.jsp").forward(request, response);
                
            } else if (user.getRole().equals("Parent")) {
                // Parent: gets their children
                List<Student> children = studentDAO.getStudentsByParent(user.getUserID());
                request.setAttribute("children", children);
                
                String studentIdStr = request.getParameter("studentID");
                int studentID;
                if (studentIdStr == null || studentIdStr.isEmpty()) {
                    studentID = children.isEmpty() ? 0 : children.get(0).getStudentID();
                } else {
                    studentID = Integer.parseInt(studentIdStr);
                }
                
                if (studentID > 0) {
                    List<Attendance> history = attDAO.getAttendanceHistory(studentID);
                    request.setAttribute("selectedStudentID", studentID);
                    request.setAttribute("history", history);
                }
                request.getRequestDispatcher("/attendance-parent.jsp").forward(request, response);
                
            } else if (user.getRole().equals("KitchenStaff") || user.getRole().equals("Manager") || user.getRole().equals("Admin")) {
                // Kitchen / Manager / Admin: sees portions list to cook
                List<Map<String, Object>> counts = attDAO.getPortionCounts(date);
                request.setAttribute("portionCounts", counts);
                request.getRequestDispatcher("/attendance-kitchen.jsp").forward(request, response);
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
        AttendanceDAO attDAO = new AttendanceDAO();
        StudentDAO studentDAO = new StudentDAO();

        if ("report-parent".equals(action)) {
            // Parent reports absence
            int studentID = Integer.parseInt(request.getParameter("studentID"));
            Date date = DateUtils.parseDate(request.getParameter("date"));
            
            // Verify child belongs to parent
            Student s = studentDAO.getStudentByID(studentID);
            if (s != null && s.getParentID() != null && s.getParentID() == user.getUserID()) {
                attDAO.reportAbsence(studentID, date, user.getUserID());
                session.setAttribute("toastMsg", "Đã báo nghỉ thành công cho ngày " + date + "!");
            }
            response.sendRedirect(request.getContextPath() + "/attendance?action=view&studentID=" + studentID);
            
        } else if ("save-teacher".equals(action)) {
            // Teacher saves checklist
            int classID = Integer.parseInt(request.getParameter("classID"));
            Date date = DateUtils.parseDate(request.getParameter("date"));
            
            List<Student> students = studentDAO.getStudentsByClass(classID);
            List<Attendance> list = new ArrayList<>();
            
            for (Student s : students) {
                Attendance att = new Attendance();
                att.setStudentID(s.getStudentID());
                att.setDate(date);
                
                String status = request.getParameter("status_" + s.getStudentID());
                if ("absent".equals(status)) {
                    att.setAbsent(true);
                    // If teacher marks absent, check if there's an excuse type
                    String excuse = request.getParameter("excused_" + s.getStudentID());
                    att.setExcused("true".equals(excuse));
                } else {
                    att.setAbsent(false);
                    att.setExcused(false);
                }
                att.setReportedAt(new java.sql.Timestamp(System.currentTimeMillis()));
                att.setReportedBy(user.getUserID());
                
                list.add(att);
            }
            
            boolean ok = attDAO.saveAttendance(list, classID, date);
            if (ok) {
                session.setAttribute("toastMsg", "Đã lưu chuyên cần ngày " + date + " thành công!");
            } else {
                session.setAttribute("toastMsg", "Lỗi lưu chuyên cần!");
            }
            response.sendRedirect(request.getContextPath() + "/attendance?action=view&classID=" + classID + "&date=" + date);
        }
    }
}
