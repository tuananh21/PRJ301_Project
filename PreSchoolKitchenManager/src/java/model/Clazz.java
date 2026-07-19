package model;

public class Clazz {
    private int classID;
    private String className;
    private int groupID;
    private AgeGroup ageGroup; // Joined field

    public Clazz() {}

    public Clazz(int classID, String className, int groupID) {
        this.classID = classID;
        this.className = className;
        this.groupID = groupID;
    }

    public int getClassID() {
        return classID;
    }

    public void setClassID(int classID) {
        this.classID = classID;
    }

    public String getClassName() {
        return className;
    }

    public void setClassName(String className) {
        this.className = className;
    }

    public int getGroupID() {
        return groupID;
    }

    public void setGroupID(int groupID) {
        this.groupID = groupID;
    }

    public AgeGroup getAgeGroup() {
        return ageGroup;
    }

    public void setAgeGroup(AgeGroup ageGroup) {
        this.ageGroup = ageGroup;
    }
}
