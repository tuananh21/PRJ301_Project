package model;

public class AgeGroup {
    private int groupID;
    private String groupName;
    private String description;

    public AgeGroup() {}

    public AgeGroup(int groupID, String groupName, String description) {
        this.groupID = groupID;
        this.groupName = groupName;
        this.description = description;
    }

    public int getGroupID() {
        return groupID;
    }

    public void setGroupID(int groupID) {
        this.groupID = groupID;
    }

    public String getGroupName() {
        return groupName;
    }

    public void setGroupName(String groupName) {
        this.groupName = groupName;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }
}
