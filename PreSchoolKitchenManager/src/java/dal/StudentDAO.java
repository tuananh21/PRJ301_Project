package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Clazz;
import model.Student;

public class StudentDAO extends DBContext {

    public List<Clazz> getAllClasses() {
        List<Clazz> list = new ArrayList<>();
        String sql = "SELECT * FROM Classes ORDER BY className ASC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            MenuDAO menuDAO = new MenuDAO();
            while (rs.next()) {
                Clazz c = new Clazz();
                c.setClassID(rs.getInt("classID"));
                c.setClassName(rs.getString("className"));
                c.setGroupID(rs.getInt("groupID"));
                c.setAgeGroup(menuDAO.getAgeGroupByID(c.getGroupID()));
                list.add(c);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Clazz getClassByID(int classID) {
        String sql = "SELECT * FROM Classes WHERE classID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, classID);
            ResultSet rs = st.executeQuery();
            MenuDAO menuDAO = new MenuDAO();
            if (rs.next()) {
                Clazz c = new Clazz();
                c.setClassID(rs.getInt("classID"));
                c.setClassName(rs.getString("className"));
                c.setGroupID(rs.getInt("groupID"));
                c.setAgeGroup(menuDAO.getAgeGroupByID(c.getGroupID()));
                return c;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Student> getAllStudents() {
        List<Student> list = new ArrayList<>();
        String sql = "SELECT * FROM Students ORDER BY studentName ASC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            UserDAO userDAO = new UserDAO();
            while (rs.next()) {
                Student s = new Student();
                s.setStudentID(rs.getInt("studentID"));
                s.setStudentName(rs.getString("studentName"));
                s.setClassID(rs.getInt("classID"));
                s.setClazz(getClassByID(s.getClassID()));
                
                int pId = rs.getInt("parentID");
                if (!rs.wasNull()) {
                    s.setParentID(pId);
                    s.setParent(userDAO.getUserByID(pId));
                }
                list.add(s);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Student getStudentByID(int studentID) {
        String sql = "SELECT * FROM Students WHERE studentID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, studentID);
            ResultSet rs = st.executeQuery();
            UserDAO userDAO = new UserDAO();
            if (rs.next()) {
                Student s = new Student();
                s.setStudentID(rs.getInt("studentID"));
                s.setStudentName(rs.getString("studentName"));
                s.setClassID(rs.getInt("classID"));
                s.setClazz(getClassByID(s.getClassID()));
                
                int pId = rs.getInt("parentID");
                if (!rs.wasNull()) {
                    s.setParentID(pId);
                    s.setParent(userDAO.getUserByID(pId));
                }
                return s;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Student> getStudentsByClass(int classID) {
        List<Student> list = new ArrayList<>();
        String sql = "SELECT * FROM Students WHERE classID = ? ORDER BY studentName ASC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, classID);
            ResultSet rs = st.executeQuery();
            UserDAO userDAO = new UserDAO();
            while (rs.next()) {
                Student s = new Student();
                s.setStudentID(rs.getInt("studentID"));
                s.setStudentName(rs.getString("studentName"));
                s.setClassID(rs.getInt("classID"));
                s.setClazz(getClassByID(s.getClassID()));
                
                int pId = rs.getInt("parentID");
                if (!rs.wasNull()) {
                    s.setParentID(pId);
                    s.setParent(userDAO.getUserByID(pId));
                }
                list.add(s);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Student> getStudentsByParent(int parentID) {
        List<Student> list = new ArrayList<>();
        String sql = "SELECT * FROM Students WHERE parentID = ? ORDER BY studentName ASC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, parentID);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                Student s = new Student();
                s.setStudentID(rs.getInt("studentID"));
                s.setStudentName(rs.getString("studentName"));
                s.setClassID(rs.getInt("classID"));
                s.setClazz(getClassByID(s.getClassID()));
                s.setParentID(parentID);
                list.add(s);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean addStudent(Student s) {
        String sql = "INSERT INTO Students (studentName, classID, parentID) VALUES (?, ?, ?)";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, s.getStudentName());
            st.setInt(2, s.getClassID());
            if (s.getParentID() != null) {
                st.setInt(3, s.getParentID());
            } else {
                st.setNull(3, java.sql.Types.INTEGER);
            }
            return st.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateStudent(Student s) {
        String sql = "UPDATE Students SET studentName = ?, classID = ?, parentID = ? WHERE studentID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, s.getStudentName());
            st.setInt(2, s.getClassID());
            if (s.getParentID() != null) {
                st.setInt(3, s.getParentID());
            } else {
                st.setNull(3, java.sql.Types.INTEGER);
            }
            st.setInt(4, s.getStudentID());
            return st.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deleteStudent(int studentID) {
        String sql = "DELETE FROM Students WHERE studentID = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, studentID);
            return st.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
