package model;

public class Student {
    private int studentID;
    private String studentName;
    private int classID;
    private Integer parentID; // Nullable
    
    private Clazz clazz; // Joined field
    private User parent; // Joined field

    public Student() {}

    public Student(int studentID, String studentName, int classID, Integer parentID) {
        this.studentID = studentID;
        this.studentName = studentName;
        this.classID = classID;
        this.parentID = parentID;
    }

    public int getStudentID() {
        return studentID;
    }

    public void setStudentID(int studentID) {
        this.studentID = studentID;
    }

    public String getStudentName() {
        return studentName;
    }

    public void setStudentName(String studentName) {
        this.studentName = studentName;
    }

    public int getClassID() {
        return classID;
    }

    public void setClassID(int classID) {
        this.classID = classID;
    }

    public Integer getParentID() {
        return parentID;
    }

    public void setParentID(Integer parentID) {
        this.parentID = parentID;
    }

    public Clazz getClazz() {
        return clazz;
    }

    public void setClazz(Clazz clazz) {
        this.clazz = clazz;
    }

    public User getParent() {
        return parent;
    }

    public void setParent(User parent) {
        this.parent = parent;
    }
}
