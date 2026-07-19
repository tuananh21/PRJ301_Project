package dal;

import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.Attendance;
import model.Student;

public class AttendanceDAO extends DBContext {

    public List<Attendance> getAttendanceByClassAndDate(int classID, Date date) {
        List<Attendance> list = new ArrayList<>();
        // Fetch all students in the class
        StudentDAO studentDAO = new StudentDAO();
        List<Student> students = studentDAO.getStudentsByClass(classID);

        String sql = "SELECT * FROM Attendance WHERE date = ? AND studentID = ?";
        try {
            for (Student s : students) {
                PreparedStatement st = connection.prepareStatement(sql);
                st.setDate(1, date);
                st.setInt(2, s.getStudentID());
                ResultSet rs = st.executeQuery();
                
                Attendance att = new Attendance();
                att.setDate(date);
                att.setStudentID(s.getStudentID());
                att.setStudent(s);
                
                if (rs.next()) {
                    att.setAttendanceID(rs.getInt("attendanceID"));
                    att.setAbsent(rs.getBoolean("isAbsent"));
                    att.setExcused(rs.getBoolean("isExcused"));
                    att.setReportedAt(rs.getTimestamp("reportedAt"));
                    int repBy = rs.getInt("reportedBy");
                    if (!rs.wasNull()) {
                        att.setReportedBy(repBy);
                    }
                } else {
                    // Default to Present if no record exists
                    att.setAbsent(false);
                    att.setExcused(false);
                }
                list.add(att);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean saveAttendance(List<Attendance> list, int classID, Date date) {
        try {
            connection.setAutoCommit(false);
            
            // Delete old records for this class on this date
            String deleteSql = "DELETE FROM Attendance WHERE date = ? AND studentID IN (SELECT studentID FROM Students WHERE classID = ?)";
            PreparedStatement deleteSt = connection.prepareStatement(deleteSql);
            deleteSt.setDate(1, date);
            deleteSt.setInt(2, classID);
            deleteSt.executeUpdate();
            
            // Insert new records
            String insertSql = "INSERT INTO Attendance (date, studentID, isAbsent, isExcused, reportedAt, reportedBy) VALUES (?, ?, ?, ?, ?, ?)";
            PreparedStatement insertSt = connection.prepareStatement(insertSql);
            
            for (Attendance a : list) {
                insertSt.setDate(1, date);
                insertSt.setInt(2, a.getStudentID());
                insertSt.setBoolean(3, a.isAbsent());
                insertSt.setBoolean(4, a.isExcused());
                
                if (a.getReportedAt() != null) {
                    insertSt.setTimestamp(5, a.getReportedAt());
                } else {
                    insertSt.setNull(5, java.sql.Types.TIMESTAMP);
                }
                
                if (a.getReportedBy() != null) {
                    insertSt.setInt(6, a.getReportedBy());
                } else {
                    insertSt.setNull(6, java.sql.Types.INTEGER);
                }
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

    // Parent reporting absence
    public boolean reportAbsence(int studentID, Date date, int parentID) {
        // Check reported time
        Timestamp now = new Timestamp(System.currentTimeMillis());
        java.time.LocalDate reportLocalDate = date.toLocalDate();
        java.time.LocalDate nowLocalDate = java.time.LocalDate.now();
        
        boolean isExcused = false;
        
        if (reportLocalDate.isAfter(nowLocalDate)) {
            // Future date is always excused
            isExcused = true;
        } else if (reportLocalDate.isEqual(nowLocalDate)) {
            // Today: check if before 7:00 AM
            LocalTime deadline = LocalTime.of(7, 0);
            LocalTime nowTime = LocalTime.now();
            if (nowTime.isBefore(deadline)) {
                isExcused = true;
            }
        }
        
        // Remove existing record for this date/student first
        String deleteSql = "DELETE FROM Attendance WHERE date = ? AND studentID = ?";
        String insertSql = "INSERT INTO Attendance (date, studentID, isAbsent, isExcused, reportedAt, reportedBy) VALUES (?, ?, 1, ?, ?, ?)";
        
        try {
            PreparedStatement deleteSt = connection.prepareStatement(deleteSql);
            deleteSt.setDate(1, date);
            deleteSt.setInt(2, studentID);
            deleteSt.executeUpdate();
            
            PreparedStatement insertSt = connection.prepareStatement(insertSql);
            insertSt.setDate(1, date);
            insertSt.setInt(2, studentID);
            insertSt.setBoolean(3, isExcused);
            insertSt.setTimestamp(4, now);
            insertSt.setInt(5, parentID);
            
            return insertSt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // Fetch Portion Counts per Class on a Date
    public List<Map<String, Object>> getPortionCounts(Date date) {
        List<Map<String, Object>> result = new ArrayList<>();
        String sql = "SELECT c.classID, c.className, c.groupID, ag.groupName, " +
                     "(SELECT COUNT(*) FROM Students s WHERE s.classID = c.classID) AS totalStudents, " +
                     "(SELECT COUNT(*) FROM Attendance a " +
                     " JOIN Students s ON a.studentID = s.studentID " +
                     " WHERE s.classID = c.classID AND a.date = ? AND a.isAbsent = 1 AND a.isExcused = 1) AS excusedAbsences " +
                     "FROM Classes c " +
                     "JOIN AgeGroups ag ON c.groupID = ag.groupID " +
                     "ORDER BY ag.groupID, c.className";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setDate(1, date);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("classID", rs.getInt("classID"));
                map.put("className", rs.getString("className"));
                map.put("groupID", rs.getInt("groupID"));
                map.put("groupName", rs.getString("groupName"));
                
                int total = rs.getInt("totalStudents");
                int excused = rs.getInt("excusedAbsences");
                int portions = total - excused;
                
                map.put("totalStudents", total);
                map.put("excusedAbsences", excused);
                map.put("portionsToCook", portions);
                
                result.add(map);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Fetch attendance log history for a student (Parent view)
    public List<Attendance> getAttendanceHistory(int studentID) {
        List<Attendance> list = new ArrayList<>();
        String sql = "SELECT * FROM Attendance WHERE studentID = ? ORDER BY date DESC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, studentID);
            ResultSet rs = st.executeQuery();
            StudentDAO studentDAO = new StudentDAO();
            Student s = studentDAO.getStudentByID(studentID);
            while (rs.next()) {
                Attendance att = new Attendance();
                att.setAttendanceID(rs.getInt("attendanceID"));
                att.setDate(rs.getDate("date"));
                att.setStudentID(studentID);
                att.setStudent(s);
                att.setAbsent(rs.getBoolean("isAbsent"));
                att.setExcused(rs.getBoolean("isExcused"));
                att.setReportedAt(rs.getTimestamp("reportedAt"));
                
                list.add(att);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
